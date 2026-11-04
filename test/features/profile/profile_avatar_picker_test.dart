import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:image_picker/image_picker.dart';
import 'package:image_picker_android/image_picker_android.dart';
import 'package:image_picker_platform_interface/image_picker_platform_interface.dart';
import 'package:nexlingo/features/profile/data/profile_avatar_picker.dart';
import 'package:nexlingo/features/profile/domain/profile_repository.dart';
import 'package:permission_handler/permission_handler.dart';

void main() {
  test('Android explicitly uses the scoped system photo picker', () async {
    final original = ImagePickerPlatform.instance;
    addTearDown(() => ImagePickerPlatform.instance = original);
    final platform = ImagePickerAndroid();
    ImagePickerPlatform.instance = platform;
    await ProfileAvatarPicker(
      picker: _Picker([]),
      access: _Access([], requiresAuthorization: false),
    ).choose();
    expect(platform.useAndroidPhotoPicker, isTrue);
  });
  for (final error in [
    MissingPluginException(),
    PlatformException(code: 'channel-error'),
  ]) {
    test(
      '$error reports unavailable installation, not denied permission',
      () async {
        final result = await ProfileAvatarPicker(
          picker: _Picker([])..error = error,
          access: _Access([], requiresAuthorization: false),
        ).choose();
        expect(
          result.failureOrNull?.cause,
          ProfileUpdateIssue.imagePickerUnavailable,
        );
      },
    );
  }
  for (final granted in [PermissionStatus.granted, PermissionStatus.limited]) {
    test('$granted opens picker without requesting again', () async {
      final events = <String>[];
      final access = _Access(events, status: granted);
      final picker = _Picker(events);
      final result = await ProfileAvatarPicker(
        picker: picker,
        access: access,
      ).choose();
      expect(result.isSuccess, isTrue);
      expect(result.dataOrNull, isNull);
      expect(events, ['check', 'pick']);
      expect(picker.fullMetadata, isFalse);
    });
  }
  test('native authorization completes before gallery opens', () async {
    final events = <String>[];
    final result = await ProfileAvatarPicker(
      picker: _Picker(events),
      access: _Access(events, response: PermissionStatus.limited),
    ).choose();
    expect(result.isSuccess, isTrue);
    expect(events, ['check', 'request', 'pick']);
  });
  for (final status in [
    PermissionStatus.denied,
    PermissionStatus.permanentlyDenied,
    PermissionStatus.restricted,
  ]) {
    test('$status never opens gallery', () async {
      final events = <String>[];
      final result = await ProfileAvatarPicker(
        picker: _Picker(events),
        access: _Access(events, status: status, response: status),
      ).choose();
      expect(
        result.failureOrNull?.cause,
        status == PermissionStatus.denied
            ? ProfileUpdateIssue.photoPermissionDenied
            : ProfileUpdateIssue.photoPermissionBlocked,
      );
      expect(
        events,
        status == PermissionStatus.denied ? ['check', 'request'] : ['check'],
      );
    });
  }
  test('system scoped picker needs no broad library permission', () async {
    final events = <String>[];
    final result = await ProfileAvatarPicker(
      picker: _Picker(events),
      access: _Access(events, requiresAuthorization: false),
    ).choose();
    expect(result.isSuccess, isTrue);
    expect(events, ['pick']);
  });
  test('native picker denial maps to actionable permission feedback', () async {
    final events = <String>[];
    final result = await ProfileAvatarPicker(
      picker: _Picker(events)..denied = true,
      access: _Access(events, requiresAuthorization: false),
    ).choose();
    expect(
      result.failureOrNull?.cause,
      ProfileUpdateIssue.photoPermissionBlocked,
    );
  });
}

class _Access implements ProfilePhotoAccess {
  _Access(
    this.events, {
    this.status = PermissionStatus.denied,
    this.response = PermissionStatus.granted,
    this.requiresAuthorization = true,
  });
  final List<String> events;
  final PermissionStatus status, response;
  @override
  final bool requiresAuthorization;
  @override
  Future<PermissionStatus> check() async {
    events.add('check');
    return status;
  }

  @override
  Future<PermissionStatus> request() async {
    events.add('request');
    return response;
  }
}

class _Picker extends ImagePicker {
  _Picker(this.events);
  final List<String> events;
  bool? fullMetadata;
  bool denied = false;
  Object? error;
  @override
  Future<XFile?> pickImage({
    required ImageSource source,
    double? maxWidth,
    double? maxHeight,
    int? imageQuality,
    CameraDevice preferredCameraDevice = CameraDevice.rear,
    bool requestFullMetadata = true,
  }) async {
    events.add('pick');
    fullMetadata = requestFullMetadata;
    if (error != null) throw error!;
    if (denied) throw PlatformException(code: 'photo_access_denied');
    return null;
  }
}
