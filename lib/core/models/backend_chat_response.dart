class BackendChatEvidence {
  final String id;
  final String label;
  final dynamic value;
  final String unit;
  final String source;
  final String detail;

  const BackendChatEvidence({
    required this.id,
    required this.label,
    required this.value,
    required this.unit,
    required this.source,
    required this.detail,
  });

  factory BackendChatEvidence.fromJson(Map<String, dynamic> json) {
    return BackendChatEvidence(
      id: json['id']?.toString() ?? '',
      label: json['label']?.toString() ?? '',
      value: json['value'],
      unit: json['unit']?.toString() ?? '',
      source: json['source']?.toString() ?? '',
      detail: json['detail']?.toString() ?? '',
    );
  }
}

class BackendChatResponse {
  final String fileId;
  final String fileName;
  final String conversationId;
  final String title;
  final String answer;
  final String status;
  final List<BackendChatEvidence> evidence;
  final String limitations;
  final String recommendation;
  final List<String> columnsUsed;

  const BackendChatResponse({
    required this.fileId,
    required this.fileName,
    required this.conversationId,
    required this.title,
    required this.answer,
    required this.status,
    required this.evidence,
    required this.limitations,
    required this.recommendation,
    required this.columnsUsed,
  });

  factory BackendChatResponse.fromJson(Map<String, dynamic> json) {
    final rawEvidence = json['evidence'];
    final evidence = <BackendChatEvidence>[];
    if (rawEvidence is List) {
      for (final item in rawEvidence) {
        if (item is Map) {
          evidence.add(
            BackendChatEvidence.fromJson(Map<String, dynamic>.from(item)),
          );
        }
      }
    }

    final rawColumns = json['columns_used'];
    return BackendChatResponse(
      fileId: json['file_id']?.toString() ?? '',
      fileName: json['filename']?.toString() ?? '',
      conversationId: json['conversation_id']?.toString() ?? '',
      title: json['title']?.toString() ?? 'نتيجة التحليل',
      answer: json['answer']?.toString() ?? '',
      status: json['status']?.toString() ?? 'insufficient',
      evidence: evidence,
      limitations: json['limitations']?.toString() ?? '',
      recommendation: json['recommendation']?.toString() ?? '',
      columnsUsed: rawColumns is List
          ? rawColumns.map((value) => value.toString()).toList()
          : const <String>[],
    );
  }
}
