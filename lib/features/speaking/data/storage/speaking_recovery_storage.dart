import 'dart:async';
import 'dart:convert';
import 'dart:io';

import 'package:nexlingo/core/logging/app_logger.dart';
import 'package:nexlingo/core/logging/crash_reporting.dart';
import 'package:path_provider/path_provider.dart';
import 'package:shared_preferences/shared_preferences.dart';

/// Serializes this feature's disk operations with account termination, not HTTP.
final class SpeakingRecoveryStorage {
  SpeakingRecoveryStorage({
    Future<SharedPreferences> Function()? preferences,
    Future<Directory> Function()? supportDirectory,
    AppLogger logger = const NoopAppLogger(),
    Future<void> Function(File)? deleteFile,
  }) : preferences = preferences ?? SharedPreferences.getInstance,
       _supportDirectory = supportDirectory ?? getApplicationSupportDirectory,
       _logger = logger,
       _deleteFile = deleteFile ?? _delete;

  final Future<SharedPreferences> Function() preferences;
  final Future<Directory> Function() _supportDirectory;
  final AppLogger _logger;
  final Future<void> Function(File) _deleteFile;
  Future<void> _tail = Future.value();
  static final _ownedName = RegExp(r'^[A-Za-z0-9_-]{8,100}\.(wav|txt)$');
  static const _cleanupPrefix = 'speaking.cleanup.v1.';
  static const _journalPrefix = 'speaking.journal.v1.';
  static const _autoplayPrefix = 'speaking.autoplay.v1.';

  static String accountKey(String account) {
    if (account.isEmpty || account == '.' || account == '..') {
      throw ArgumentError('Invalid recovery owner.');
    }
    return Uri.encodeComponent(account);
  }

  static Future<void> _delete(File file) async => file.delete();

  Future<T> _serial<T>(Future<T> Function() action) {
    final result = Completer<T>();
    _tail = _tail.then((_) async {
      try {
        result.complete(await action());
      } catch (error, stack) {
        _logger.error('Speaking recovery storage operation failed.');
        CrashReporting.instance.record(
          error,
          stack,
          origin: CrashOrigin.storage,
        );
        result.completeError(error, stack);
      }
    });
    return result.future;
  }

  Future<T> run<T>(String account, Future<T> Function() action) =>
      _serial(() async {
        final prefs = await preferences();
        if (prefs.getBool('$_cleanupPrefix$account') == true) {
          await _purge(account, prefs);
        }
        return action();
      });

  Future<Directory> _base() async {
    final support = await _supportDirectory();
    final canonical = await support.resolveSymbolicLinks();
    final base = Directory('$canonical/speaking_uploads');
    await _requireDirectoryOrAbsent(base);
    return base;
  }

  Future<Directory> root(String account) async {
    if (accountKey(Uri.decodeComponent(account)) != account) {
      throw const FileSystemException('Invalid recovery owner.');
    }
    final base = await _base();
    final directory = Directory('${base.path}/$account');
    if (directory.absolute.parent.path != base.absolute.path) {
      throw const FileSystemException('Invalid recovery directory.');
    }
    await _requireDirectoryOrAbsent(directory);
    return directory;
  }

  static Future<void> _requireDirectoryOrAbsent(Directory directory) async {
    final type = await FileSystemEntity.type(
      directory.path,
      followLinks: false,
    );
    if (type != FileSystemEntityType.notFound &&
        type != FileSystemEntityType.directory) {
      throw const FileSystemException('Unsafe recovery directory.');
    }
  }

  Future<bool> owns(String account, String path) async {
    final directory = await root(account);
    final file = File(path).absolute;
    if (file.parent.path != directory.absolute.path ||
        !_ownedName.hasMatch(file.uri.pathSegments.last)) {
      return false;
    }
    final type = await FileSystemEntity.type(file.path, followLinks: false);
    return type == FileSystemEntityType.file ||
        type == FileSystemEntityType.notFound;
  }

  Future<void> purgeAccount(String? accountId) {
    if (accountId == null) return reconcile(null);
    final account = accountKey(accountId);
    return _serial(() async => _purge(account, await preferences()));
  }

  Future<void> _purge(String account, SharedPreferences prefs) async {
    // A durable tombstone prevents interrupted cleanup from becoming recovery.
    if (!await prefs.setBool('$_cleanupPrefix$account', true)) {
      throw const FileSystemException('Could not mark recovery cleanup.');
    }
    final directory = await root(account);
    if (await directory.exists()) {
      await for (final entity in directory.list(followLinks: false)) {
        if (entity is! File || !await owns(account, entity.path)) {
          throw const FileSystemException('Unexpected recovery entry.');
        }
        await _deleteFile(entity);
      }
      await directory.delete(); // Never recursive; every entry was verified.
    }
    final autoplayPrefix = '$_autoplayPrefix$account.';
    final keys = prefs
        .getKeys()
        .where(
          (key) =>
              key == '$_journalPrefix$account' ||
              (key == '$_journalPrefix$account.reports' &&
                  _isReportList(prefs.get(key))) ||
              (key.startsWith(autoplayPrefix) &&
                  RegExp(
                    r'^\d+$',
                  ).hasMatch(key.substring(autoplayPrefix.length))),
        )
        .toList();
    for (final key in keys) {
      if (!await prefs.remove(key)) {
        throw const FileSystemException('Recovery metadata cleanup failed.');
      }
    }
    if (!await prefs.remove('$_cleanupPrefix$account')) {
      throw const FileSystemException(
        'Recovery cleanup acknowledgement failed.',
      );
    }
  }

  static bool _isReportList(Object? value) {
    if (value is! String) return false;
    try {
      return jsonDecode(value) is List;
    } on FormatException {
      return false;
    }
  }

  /// At secure session restoration, keep only that account's valid recovery.
  /// Inactive account directories include orphaned files never journaled.
  Future<void> reconcile(String? activeAccountId) => _serial(() async {
    final active = activeAccountId == null ? null : accountKey(activeAccountId);
    final prefs = await preferences();
    final accounts = <String>{};
    final base = await _base();
    if (await base.exists()) {
      await for (final entry in base.list(followLinks: false)) {
        if (entry is! Directory) {
          throw const FileSystemException('Unsafe recovery entry.');
        }
        accounts.add(entry.uri.pathSegments.where((s) => s.isNotEmpty).last);
      }
    }
    for (final key in prefs.getKeys()) {
      if (key.startsWith(_cleanupPrefix)) {
        accounts.add(key.substring(_cleanupPrefix.length));
      }
      if (key.startsWith(_journalPrefix)) {
        final suffix = key.substring(_journalPrefix.length);
        accounts.add(
          suffix.endsWith('.reports') && _isReportList(prefs.get(key))
              ? suffix.substring(0, suffix.length - 8)
              : suffix,
        );
      }
      if (key.startsWith(_autoplayPrefix)) {
        final suffix = key.substring(_autoplayPrefix.length);
        final separator = suffix.lastIndexOf('.');
        if (separator > 0) accounts.add(suffix.substring(0, separator));
      }
    }
    for (final account in accounts) {
      if (account != active ||
          prefs.getBool('$_cleanupPrefix$account') == true) {
        await _purge(account, prefs);
      }
    }
  });
}
