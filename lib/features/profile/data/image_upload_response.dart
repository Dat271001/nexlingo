final class ImageUploadResponse {
  ImageUploadResponse.fromJson(Map<String, dynamic> json) {
    final data = json['data'];
    final value = data is Map ? data['url'] : null;
    final uri = value is String ? Uri.tryParse(value.trim()) : null;
    if (json['success'] != true ||
        uri == null ||
        !uri.hasAuthority ||
        (uri.scheme != 'https' && uri.scheme != 'http')) {
      throw const FormatException('Invalid image upload response.');
    }
    url = uri.toString();
  }
  late final String url;
}
