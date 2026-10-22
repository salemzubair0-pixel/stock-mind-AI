import 'dart:io';

import '../models/discovered_file_item.dart';

List<DiscoveredFileItem>? _cachedFiles;
DateTime? _lastScanTime;

Future<List<DiscoveredFileItem>> scanDeviceFiles({
  bool forceRefresh = false,
}) async {
  if (!forceRefresh && _cachedFiles != null && _lastScanTime != null) {
    if (DateTime.now().difference(_lastScanTime!) < const Duration(seconds: 30)) {
      return _cachedFiles!;
    }
  }

  final results = <DiscoveredFileItem>[];
  final seenPaths = <String>{};
  // Android emulator commonly places host-dropped files in Download or
  // Pictures/shared. Other directories are best-effort only due scoped storage.
  const candidateDirs = <String>[
    '/storage/emulated/0/Pictures/shared',
    '/sdcard/Pictures/shared',
    '/storage/emulated/0/Download',
    '/sdcard/Download',
    '/storage/emulated/0/Documents',
    '/sdcard/Documents',
    '/storage/emulated/0/Pictures',
    '/sdcard/Pictures',
  ];

  for (final dirPath in candidateDirs) {
    try {
      final dir = Directory(dirPath);
      if (!await dir.exists()) continue;

      var scannedCount = 0;
      await for (final entity in dir.list(followLinks: false)) {
        scannedCount++;
        if (scannedCount > 40) break;
        if (entity is! File) continue;

        final path = entity.path;
        if (seenPaths.contains(path)) continue;

        final rawName = path.split(Platform.pathSeparator).last;
        final ext = rawName.toLowerCase().split('.').last;
        if (!const {'xlsx', 'xls', 'csv'}.contains(ext)) continue;

        try {
          final stat = await entity.stat();
          String cleanName = rawName;
          try {
            cleanName = Uri.decodeComponent(rawName);
          } catch (_) {}

          seenPaths.add(path);
          results.add(
            DiscoveredFileItem(
              path: path,
              rawName: rawName,
              cleanFileName: cleanName,
              sizeBytes: stat.size,
              sizeFormatted: _formatBytes(stat.size),
              extension: ext,
              lastModified: stat.modified,
            ),
          );
          if (results.length >= 15) break;
        } catch (_) {
          // One unreadable entry must not stop the scan of other directories.
        }
      }
    } catch (_) {
      // Scoped storage or missing folders are expected on several Android
      // versions. The system file picker remains the reliable fallback.
    }
    if (results.length >= 15) break;
  }

  results.sort((a, b) => b.lastModified.compareTo(a.lastModified));
  _cachedFiles = results;
  _lastScanTime = DateTime.now();
  return results;
}

String _formatBytes(int bytes) {
  if (bytes <= 0) return '0 B';
  if (bytes < 1024) return '$bytes B';
  if (bytes < 1024 * 1024) return '${(bytes / 1024).toStringAsFixed(1)} KB';
  return '${(bytes / (1024 * 1024)).toStringAsFixed(2)} MB';
}
