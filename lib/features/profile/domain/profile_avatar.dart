import 'dart:typed_data';

/// A bounded local draft. It becomes an avatar only after the profile PUT succeeds.
final class ProfileAvatar {
  const ProfileAvatar({required this.bytes, required this.mimeType});
  static const maxBytes = 5 * 1024 * 1024;
  final Uint8List bytes;
  final String mimeType;
}
