class BackendAnalysisResult {
  final String fileId;
  final String fileName;
  final String status;
  final Map<String, dynamic> understanding;
  final Map<String, dynamic> analysis;
  final Map<String, dynamic> dashboard;

  const BackendAnalysisResult({
    required this.fileId,
    required this.fileName,
    required this.status,

    required this.understanding,
    required this.analysis,
    required this.dashboard,
  });

  factory BackendAnalysisResult.fromJson(Map<String, dynamic> json) {
    final fileValue = json['file'];
    final file = fileValue is Map
        ? Map<String, dynamic>.from(fileValue)
        : <String, dynamic>{};

    final understandingValue = json['understanding'];
    final analysisValue = json['analysis'];
    final dashboardValue = json['dashboard'];

    if (analysisValue is! Map) {
      throw const FormatException(
        'استجابة الخادم لا تحتوي على نتائج تحليل صالحة.',
      );
    }

    return BackendAnalysisResult(
      fileId: file['id']?.toString() ?? '',
      fileName: file['name']?.toString() ?? 'ملف التحليل',
      status: file['status']?.toString() ?? 'completed',
      understanding: understandingValue is Map
          ? Map<String, dynamic>.from(understandingValue)
          : <String, dynamic>{},
      analysis: Map<String, dynamic>.from(analysisValue),
      dashboard: dashboardValue is Map
          ? Map<String, dynamic>.from(dashboardValue)
          : <String, dynamic>{},
    );
  }
}
