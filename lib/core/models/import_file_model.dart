class DiscoveredColumn {
  final String name;
  final String icon;
  final String type;

  const DiscoveredColumn({
    required this.name,
    required this.icon,
    required this.type,
  });
}

class ImportFileModel {
  final String name;
  final String size;
  final String fileType;
  final int rowCount;
  final int columnCount;
  final String encoding;
  final String encryptionStandard;
  final int matrixRecords;
  final double dataPurityPercentage;
  final List<DiscoveredColumn> columns;
  final int additionalColumnsCount;

  // Automated Pre-checks Metadata
  final String encodingStatus;
  final bool isEncodingValid;
  final String fieldsMatchStatus;
  final bool isFieldsMatchValid;

  // Realtime Upload Metrics
  final double progress; // 0.0 to 1.0
  final String speed; // e.g. "820 KB/s"
  final String remainingTime; // e.g. "~ 3 ثوانٍ"
  final String transferredSize; // e.g. "1.87 MB"
  final int completedChunks;
  final int totalChunks;

  // Failure metadata
  final String? errorCode;
  final double? stoppedAtPercentage;
  final int? timeoutSeconds;
  final int? lostPackets;

  const ImportFileModel({
    required this.name,
    required this.size,
    required this.fileType,
    required this.rowCount,
    required this.columnCount,
    this.encoding = 'UTF-8',
    this.encodingStatus = 'سليم',
    this.isEncodingValid = true,
    this.fieldsMatchStatus = 'متطابق',
    this.isFieldsMatchValid = true,
    this.encryptionStandard = 'SHA-256',
    this.matrixRecords = 154200,
    this.dataPurityPercentage = 99.8,
    this.columns = const [],
    this.additionalColumnsCount = 13,
    this.progress = 0.0,
    this.speed = '820 KB/s',
    this.remainingTime = '~ 3 ثوانٍ',
    this.transferredSize = '1.87 MB',
    this.completedChunks = 412,
    this.totalChunks = 528,
    this.errorCode,
    this.stoppedAtPercentage,
    this.timeoutSeconds,
    this.lostPackets,
  });

  /// Factory for the default mock data matching the UI screenshots
  factory ImportFileModel.defaultMock() {
    return const ImportFileModel(
      name: 'sales_data.xlsx',
      size: '2.4 MB',
      fileType: 'Excel Spreadsheet',
      rowCount: 14820,
      columnCount: 18,
      encoding: 'UTF-8 / Windows 1256',
      encodingStatus: 'سليم',
      isEncodingValid: true,
      fieldsMatchStatus: 'متطابق',
      isFieldsMatchValid: true,
      encryptionStandard: 'SHA-256',
      matrixRecords: 154200,
      dataPurityPercentage: 99.8,
      columns: [
        DiscoveredColumn(name: 'Transaction_Date', icon: '📅', type: 'Date'),
        DiscoveredColumn(name: 'SKU', icon: '#', type: 'String'),
        DiscoveredColumn(name: 'Total_Revenue', icon: '💵', type: 'Currency'),
        DiscoveredColumn(name: 'Units_Sold', icon: '#', type: 'Integer'),
        DiscoveredColumn(name: 'Margin', icon: '%', type: 'Percentage'),
      ],
      additionalColumnsCount: 13,
      progress: 0.81,
      speed: '820 KB/s',
      remainingTime: 'حوالي 3 ثوانٍ',
      transferredSize: '1.87 MB',
      completedChunks: 412,
      totalChunks: 528,
      errorCode: 'ERR_UPLOAD_TIMEOUT',
      stoppedAtPercentage: 68.0,
      timeoutSeconds: 45,
      lostPackets: 3,
    );
  }

  factory ImportFileModel.empty() {
    return const ImportFileModel(
      name: 'لم يتم اختيار ملف',
      size: '—',
      fileType: '—',
      rowCount: 0,
      columnCount: 0,
      encoding: 'غير محدد',
      encodingStatus: 'بانتظار الملف',
      isEncodingValid: false,
      fieldsMatchStatus: 'بانتظار الملف',
      isFieldsMatchValid: false,
      encryptionStandard: 'غير محدد',
      matrixRecords: 0,
      dataPurityPercentage: 0,
      columns: [],
      additionalColumnsCount: 0,
      progress: 0,
      speed: '—',
      remainingTime: '—',
      transferredSize: '—',
      completedChunks: 0,
      totalChunks: 0,
    );
  }

  ImportFileModel copyWith({
    String? name,
    String? size,
    String? fileType,
    int? rowCount,
    int? columnCount,
    String? encoding,
    String? encodingStatus,
    bool? isEncodingValid,
    String? fieldsMatchStatus,
    bool? isFieldsMatchValid,
    String? encryptionStandard,
    int? matrixRecords,
    double? dataPurityPercentage,
    List<DiscoveredColumn>? columns,
    int? additionalColumnsCount,
    double? progress,
    String? speed,
    String? remainingTime,
    String? transferredSize,
    int? completedChunks,
    int? totalChunks,
    String? errorCode,
    double? stoppedAtPercentage,
    int? timeoutSeconds,
    int? lostPackets,
  }) {
    return ImportFileModel(
      name: name ?? this.name,
      size: size ?? this.size,
      fileType: fileType ?? this.fileType,
      rowCount: rowCount ?? this.rowCount,
      columnCount: columnCount ?? this.columnCount,
      encoding: encoding ?? this.encoding,
      encodingStatus: encodingStatus ?? this.encodingStatus,
      isEncodingValid: isEncodingValid ?? this.isEncodingValid,
      fieldsMatchStatus: fieldsMatchStatus ?? this.fieldsMatchStatus,
      isFieldsMatchValid: isFieldsMatchValid ?? this.isFieldsMatchValid,
      encryptionStandard: encryptionStandard ?? this.encryptionStandard,
      matrixRecords: matrixRecords ?? this.matrixRecords,
      dataPurityPercentage: dataPurityPercentage ?? this.dataPurityPercentage,
      columns: columns ?? this.columns,
      additionalColumnsCount:
          additionalColumnsCount ?? this.additionalColumnsCount,
      progress: progress ?? this.progress,
      speed: speed ?? this.speed,
      remainingTime: remainingTime ?? this.remainingTime,
      transferredSize: transferredSize ?? this.transferredSize,
      completedChunks: completedChunks ?? this.completedChunks,
      totalChunks: totalChunks ?? this.totalChunks,
      errorCode: errorCode ?? this.errorCode,
      stoppedAtPercentage: stoppedAtPercentage ?? this.stoppedAtPercentage,
      timeoutSeconds: timeoutSeconds ?? this.timeoutSeconds,
      lostPackets: lostPackets ?? this.lostPackets,
    );
  }
}
