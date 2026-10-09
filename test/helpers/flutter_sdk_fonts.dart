Uri flutterMaterialFontsUri(Uri packageConfigUri, String flutterRootUri) {
  final root = packageConfigUri.resolve(flutterRootUri);
  // rootUri may be relative or already end with a directory separator.
  final directory = root.path.endsWith('/')
      ? root
      : root.replace(path: '${root.path}/');
  return directory.resolve('../../bin/cache/artifacts/material_fonts/');
}
