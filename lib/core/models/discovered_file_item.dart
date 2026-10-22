import '../services/file_bytes_reader.dart';

class DiscoveredFileItem {
  final String path;
  final String rawName;
  final String cleanFileName;
  final int sizeBytes;
  final String sizeFormatted;
  final String extension;
  final DateTime lastModified;

  const DiscoveredFileItem({
    required this.path,
    required this.rawName,
    required this.cleanFileName,
    required this.sizeBytes,
    required this.sizeFormatted,
    required this.extension,
    required this.lastModified,
  });

  Future<List<int>> readBytes() => readFileBytes(path);
}
