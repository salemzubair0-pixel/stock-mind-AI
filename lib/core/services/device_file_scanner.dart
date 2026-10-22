import '../models/discovered_file_item.dart';
import 'device_file_scanner_platform_stub.dart'
    if (dart.library.io) 'device_file_scanner_platform_io.dart' as platform;

export '../models/discovered_file_item.dart';

/// Cross-platform facade: the browser build never imports dart:io. Native
/// filesystem scanning is provided by the conditional IO implementation.
class DeviceFileScanner {
  static Future<List<DiscoveredFileItem>> scanDeviceFiles({
    bool forceRefresh = false,
  }) => platform.scanDeviceFiles(forceRefresh: forceRefresh);

  static String cleanFileName(String name) {
    try {
      return Uri.decodeComponent(name);
    } catch (_) {
      return name;
    }
  }
}
