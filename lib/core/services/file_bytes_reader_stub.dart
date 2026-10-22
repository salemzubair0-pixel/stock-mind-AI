Future<List<int>> readFileBytes(String path) async {
  throw UnsupportedError('Direct file paths are not available on this platform.');
}

Future<bool> localFileExists(String path) async => false;
