final class BackendLocalizedText {
  const BackendLocalizedText({this.en, this.vi});

  final String? en;
  final String? vi;

  String? resolve(String languageCode) {
    if (languageCode.toLowerCase().startsWith('vi')) {
      return vi ?? en;
    }

    return en ?? vi;
  }
}
