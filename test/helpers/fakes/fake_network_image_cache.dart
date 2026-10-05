import 'dart:async';
import 'dart:typed_data';

import 'package:cached_network_image/cached_network_image.dart';
// These transitive types are exposed by cached_network_image's cache test seam.
// No custom production cache or extra runtime dependency is needed.
// ignore: depend_on_referenced_packages
import 'package:file/file.dart';
import 'package:flutter/painting.dart';
// ignore: depend_on_referenced_packages
import 'package:flutter_cache_manager/flutter_cache_manager.dart';
import 'package:flutter_test/flutter_test.dart';

FakeNetworkImageCache installNetworkImageCache({
  bool pending = false,
  Uint8List? bytes,
}) {
  final previous = CachedNetworkImageProvider.defaultCacheManager;
  final cache = FakeNetworkImageCache(pending: pending, bytes: bytes);
  PaintingBinding.instance.imageCache.clear();
  PaintingBinding.instance.imageCache.clearLiveImages();
  CachedNetworkImageProvider.defaultCacheManager = cache;
  addTearDown(() async {
    CachedNetworkImageProvider.defaultCacheManager = previous;
    PaintingBinding.instance.imageCache.clear();
    PaintingBinding.instance.imageCache.clearLiveImages();
    await cache.dispose();
  });
  return cache;
}

final class FakeNetworkImageCache extends Fake implements BaseCacheManager {
  FakeNetworkImageCache({required this.pending, this.bytes});
  final bool pending;
  final Uint8List? bytes;
  final requests = <String>[];
  final _streams = <String, StreamController<FileResponse>>{};

  @override
  Stream<FileResponse> getFileStream(
    String url, {
    String? key,
    Map<String, String>? headers,
    bool withProgress = false,
  }) {
    requests.add(url);
    if (!pending) {
      return bytes == null
          ? Stream.error(StateError('Fixture image unavailable'))
          : Stream.value(_file(url, bytes!));
    }
    final stream = StreamController<FileResponse>();
    _streams[url] = stream;
    return stream.stream;
  }

  void succeed(String url, Uint8List bytes) =>
      _streams[url]!.add(_file(url, bytes));
  void fail(String url) =>
      _streams[url]!.addError(StateError('Fixture image unavailable'));

  FileInfo _file(String url, Uint8List bytes) =>
      FileInfo(_ImageFile(bytes), FileSource.Cache, DateTime.utc(2100), url);

  @override
  Future<void> dispose() async {
    for (final stream in _streams.values) {
      await stream.close();
    }
  }
}

final class _ImageFile extends Fake implements File {
  _ImageFile(this.bytes);
  final Uint8List bytes;
  @override
  Future<Uint8List> readAsBytes() async => bytes;
}
