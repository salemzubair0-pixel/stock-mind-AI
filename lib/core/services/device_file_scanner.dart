import 'dart:io';
import 'package:flutter/foundation.dart';

class DiscoveredFileItem {
  final String path;
  final String rawName;
  final String cleanFileName;
  final int sizeBytes;
  final String sizeFormatted;
  final String extension;
  final DateTime lastModified;

  DiscoveredFileItem({
    required this.path,
    required this.rawName,
    required this.cleanFileName,
    required this.sizeBytes,
    required this.sizeFormatted,
    required this.extension,
    required this.lastModified,
  });

  Future<List<int>> readBytes() async {
    final file = File(path);
    return file.readAsBytes();
  }
}

class DeviceFileScanner {
  // In-memory cache to make repeated calls instantaneous
  static List<DiscoveredFileItem>? _cachedFiles;
  static DateTime? _lastScanTime;

  /// Scans common Android directories for Excel (.xlsx, .xls) and CSV (.csv) files asynchronously
  static Future<List<DiscoveredFileItem>> scanDeviceFiles({bool forceRefresh = false}) async {
    if (kIsWeb) return [];

    // Return cached results if available and recent (within 30 seconds) unless force refresh requested
    if (!forceRefresh && _cachedFiles != null && _lastScanTime != null) {
      if (DateTime.now().difference(_lastScanTime!) < const Duration(seconds: 30)) {
        return _cachedFiles!;
      }
    }

    final results = <DiscoveredFileItem>[];
    final seenPaths = <String>{};

    // Strictly targeted lightweight folders (prioritizing Android Emulator drop destination: Pictures/shared)
    final candidateDirs = <String>[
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

        // Use non-blocking asynchronous stream with item count cap
        int scannedCount = 0;
        await for (final entity in dir.list(followLinks: false)) {
          scannedCount++;
          if (scannedCount > 40) break; // Don't over-scan single folders

          if (entity is! File) continue;
          final path = entity.path;
          if (seenPaths.contains(path)) continue;

          final rawName = path.split(Platform.pathSeparator).last;
          final ext = rawName.toLowerCase().split('.').last;

          if (ext == 'xlsx' || ext == 'xls' || ext == 'csv') {
            try {
              final stat = await entity.stat();
              String cleanName = rawName;
              try {
                // Decode URL-encoded Arabic file names like %D8%A8%D9%8A...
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

              // Cap total results to 15 to keep list rendering ultra-fast
              if (results.length >= 15) break;
            } catch (_) {}
          }
        }
      } catch (_) {
        // Skip inaccessible folders cleanly without throwing or lagging
      }

      if (results.length >= 15) break;
    }

    // Sort newest modified first
    results.sort((a, b) => b.lastModified.compareTo(a.lastModified));
    _cachedFiles = results;
    _lastScanTime = DateTime.now();
    return results;
  }

  /// Decode URL-encoded or raw file name cleanly
  static String cleanFileName(String name) {
    try {
      return Uri.decodeComponent(name);
    } catch (_) {
      return name;
    }
  }

  static String _formatBytes(int bytes) {
    if (bytes <= 0) return '0 B';
    if (bytes < 1024) return '$bytes B';
    if (bytes < 1024 * 1024) return '${(bytes / 1024).toStringAsFixed(1)} KB';
    return '${(bytes / (1024 * 1024)).toStringAsFixed(2)} MB';
  }
}
