import 'file_bytes_reader_stub.dart'
    if (dart.library.io) 'file_bytes_reader_io.dart' as platform;

Future<List<int>> readFileBytes(String path) => platform.readFileBytes(path);

Future<bool> localFileExists(String path) => platform.localFileExists(path);
