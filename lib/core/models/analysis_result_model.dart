/// Model representing the comprehensive analysis result of an uploaded Excel or CSV file.
class AnalysisResultModel {
  final String fileName;
  final int fileSizeBytes;
  final String fileSizeFormatted;
  final String fileType; // 'Excel Spreadsheet' or 'CSV Document'
  final List<String> headers;
  final List<List<dynamic>> rows;
  final int totalRows;
  final int totalColumns;
  final double dataHealthPercentage;
  final Map<String, String> columnTypes; // columnName -> 'numeric' | 'category' | 'date'
  final Map<String, NumericSummary> numericSummaries;
  final Map<String, Map<String, int>> categoricalDistributions;
  final List<String> aiInsights;
  final DateTime parsedAt;
  final int processingDurationMs;
  final bool isSampleDemo;
  final String? backendFileId;
  final bool isBackendConnected;
  final String? backendMessage;

  const AnalysisResultModel({
    required this.fileName,
    required this.fileSizeBytes,
    required this.fileSizeFormatted,
    required this.fileType,
    required this.headers,
    required this.rows,
    required this.totalRows,
    required this.totalColumns,
    required this.dataHealthPercentage,
    required this.columnTypes,
    required this.numericSummaries,
    required this.categoricalDistributions,
    required this.aiInsights,
    required this.parsedAt,
    required this.processingDurationMs,
    this.isSampleDemo = false,
    this.backendFileId,
    this.isBackendConnected = false,
    this.backendMessage,
  });
}

class NumericSummary {
  final double sum;
  final double average;
  final double min;
  final double max;
  final int validCount;

  const NumericSummary({
    required this.sum,
    required this.average,
    required this.min,
    required this.max,
    required this.validCount,
  });

  String get formattedSum {
    if (sum >= 1000000) {
      return '${(sum / 1000000).toStringAsFixed(2)} مليون';
    } else if (sum >= 1000) {
      return '${(sum / 1000).toStringAsFixed(1)} ألف';
    }
    return sum.toStringAsFixed(2);
  }

  String get formattedAverage {
    return average.toStringAsFixed(2);
  }
}
