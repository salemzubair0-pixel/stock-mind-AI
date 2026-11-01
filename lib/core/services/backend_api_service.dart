import 'dart:async';
import 'dart:convert';
import 'package:flutter/foundation.dart';
import 'package:http/http.dart' as http;

import '../models/backend_analysis_result.dart';
import '../models/backend_chat_response.dart';

class BackendUploadData {
  final String fileId;
  final String filename;
  final String extension;
  final int size;
  final int rows;
  final int columnsCount;
  final String status;

  BackendUploadData({
    required this.fileId,
    required this.filename,
    required this.extension,
    required this.size,
    required this.rows,
    required this.columnsCount,
    required this.status,
  });

  factory BackendUploadData.fromJson(Map<String, dynamic> json) {
    return BackendUploadData(
      fileId: json['file_id']?.toString() ?? '',
      filename: json['filename']?.toString() ?? '',
      extension: json['extension']?.toString() ?? '',
      size: (json['size'] as num?)?.toInt() ?? 0,
      rows: (json['rows'] as num?)?.toInt() ?? 0,
      columnsCount: (json['columns_count'] as num?)?.toInt() ?? 0,
      status: json['status']?.toString() ?? 'uploaded',
    );
  }
}

class BackendUnderstandingResult {
  final String fileId;
  final String filename;
  final dynamic rawUnderstanding;
  final List<String> extractedInsights;

  BackendUnderstandingResult({
    required this.fileId,
    required this.filename,
    required this.rawUnderstanding,
    required this.extractedInsights,
  });

  factory BackendUnderstandingResult.fromJson(Map<String, dynamic> json) {
    final raw = json['understanding'];
    final insights = <String>[];

    if (raw != null) {
      if (raw is Map) {
        raw.forEach((k, v) {
          if (v is String) {
            insights.add('$k: $v');
          } else if (v is List) {
            insights.add('$k: ${v.join('، ')}');
          } else if (v is Map) {
            insights.add(
              '$k: ${v.entries.map((e) => "${e.key}: ${e.value}").join(" | ")}',
            );
          } else {
            insights.add('$k: $v');
          }
        });
      } else if (raw is List) {
        for (final item in raw) {
          insights.add(item.toString());
        }
      } else {
        insights.add(raw.toString());
      }
    }

    return BackendUnderstandingResult(
      fileId: json['file_id']?.toString() ?? '',
      filename: json['filename']?.toString() ?? '',
      rawUnderstanding: raw,
      extractedInsights: insights,
    );
  }
}

class BackendApiService {
  static String? _customBaseUrl;

  /// Default live backend URL hosted on Render
  static const String liveBackendUrl = 'http://127.0.0.1:8000/';

  /// Returns live Render URL by default across all platforms (Android, Web, iOS, Desktop)
  static String get defaultBaseUrl => liveBackendUrl;

  static String get baseUrl => _customBaseUrl ?? defaultBaseUrl;

  static void setBaseUrl(String url) {
    String cleanUrl = url.trim();
    if (cleanUrl.endsWith('/')) {
      cleanUrl = cleanUrl.substring(0, cleanUrl.length - 1);
    }
    _customBaseUrl = cleanUrl;
  }

  /// Check /api/health/
  static Future<Map<String, dynamic>> checkHealth() async {
    final uri = Uri.parse('$baseUrl/api/health/');
    try {
      final response = await http.get(uri).timeout(const Duration(seconds: 6));
      if (response.statusCode == 200) {
        final body = jsonDecode(utf8.decode(response.bodyBytes));
        return {
          'online': true,
          'message': body['message'] ?? 'الباك إند متصل ويعمل بنجاح',
        };
      }
      return {
        'online': false,
        'message': 'استجاب الخادم برمز (${response.statusCode})',
      };
    } catch (e) {
      return {
        'online': false,
        'message': 'تعذر الاتصال بالخادم على $baseUrl: $e',
      };
    }
  }

  /// Upload file to Django Backend: POST /api/upload/
  static Future<BackendUploadData> uploadFile({
    required List<int> bytes,
    required String fileName,
    http.Client? client,
  }) async {
    final uri = Uri.parse('$baseUrl/api/upload/');

    final request = http.MultipartRequest('POST', uri)
      ..headers['Accept'] = 'application/json'
      ..files.add(
        http.MultipartFile.fromBytes('file', bytes, filename: fileName),
      );

    final ownsClient = client == null;
    final requestClient = client ?? http.Client();

    late http.Response response;

    try {
      final streamedResponse = await requestClient
          .send(request)
          .timeout(const Duration(seconds: 240));

      response = await http.Response.fromStream(streamedResponse);
    } on TimeoutException {
      throw Exception('انتهت مهلة رفع الملف. حاول مجددًا.');
    } catch (e) {
      final lowerMessage = e.toString().toLowerCase();
      if (kIsWeb &&
          (lowerMessage.contains('xmlhttprequest') ||
              lowerMessage.contains('clientexception') ||
              lowerMessage.contains('cors') ||
              lowerMessage.contains('failed to fetch'))) {
        throw Exception(
          'رفض المتصفح الاتصال بخادم الرفع. يلزم السماح بعنوان الويب الحالي في إعدادات CORS بخادم Django؛ لا يمكن تجاوز هذا القيد من تطبيق Flutter.',
        );
      }
      throw Exception('تعذر رفع الملف إلى الخادم: $e');
    } finally {
      if (ownsClient) {
        requestClient.close();
      }
    }

    Map<String, dynamic> decoded = {};

    try {
      final value = jsonDecode(utf8.decode(response.bodyBytes));

      if (value is Map) {
        decoded = Map<String, dynamic>.from(value);
      }
    } catch (_) {
      // تجاهل صفحات الخطأ غير المهيكلة.
    }

    if ((response.statusCode == 201 || response.statusCode == 200) &&
        decoded['status'] == 'success') {
      final value = decoded['data'];

      if (value is! Map) {
        throw Exception('استجابة الرفع لا تحتوي على بيانات الملف.');
      }

      final uploaded = BackendUploadData.fromJson(
        Map<String, dynamic>.from(value),
      );

      if (uploaded.fileId.isEmpty) {
        throw Exception('لم يرجع الخادم معرّف الملف.');
      }

      return uploaded;
    }

    final message =
        decoded['message'] ??
        decoded['error'] ??
        'فشل الرفع. رمز الخادم: ${response.statusCode}';

    throw Exception(message.toString());
  }

  static Future<BackendAnalysisResult> analyzeFile(String fileId) async {
    final uri = Uri.parse('$baseUrl/api/upload/$fileId/analyze/');

    http.Response response;

    try {
      response = await http
          .post(uri, headers: const {'Accept': 'application/json'})
          .timeout(const Duration(seconds: 240));
    } on TimeoutException {
      throw Exception('انتهت مهلة التحليل. تحقق من الخادم ثم حاول مجددًا.');
    } catch (e) {
      throw Exception('تعذر الاتصال بالخادم لتحليل الملف: $e');
    }

    Map<String, dynamic> decoded = {};

    try {
      final value = jsonDecode(utf8.decode(response.bodyBytes));

      if (value is Map) {
        decoded = Map<String, dynamic>.from(value);
      }
    } catch (_) {
      // قد يرجع الخادم صفحة خطأ بدل JSON.
    }

    if (response.statusCode == 200 && decoded['success'] == true) {
      return BackendAnalysisResult.fromJson(decoded);
    }

    final message =
        decoded['error'] ??
        decoded['message'] ??
        'فشل التحليل. رمز الخادم: ${response.statusCode}';

    throw Exception(message.toString());
  }

  /// Call AI Understanding: POST /api/upload/<uuid:file_id>/understand/
  static Future<BackendUnderstandingResult> understandData(
    String fileId,
  ) async {
    final uri = Uri.parse('$baseUrl/api/upload/$fileId/understand/');
    http.Response response;
    try {
      response = await http.post(uri).timeout(const Duration(seconds: 60));
    } catch (e) {
      throw Exception(
        'تعذر استلام نتيجة تحليل الذكاء الاصطناعي من الباك إند: $e',
      );
    }

    final decoded = jsonDecode(utf8.decode(response.bodyBytes));
    if (response.statusCode == 200 && decoded['status'] == 'success') {
      final dataMap = decoded['data'] as Map<String, dynamic>;
      return BackendUnderstandingResult.fromJson(dataMap);
    } else {
      final errorMsg =
          decoded['message'] ?? 'فشل تحليل الذكاء الاصطناعي في الباك إند';
      throw Exception(errorMsg);
    }
  }

  /// Send a question about the currently analyzed file. The backend keeps
  /// temporary conversation memory scoped to this file + conversation ID.
  static Future<BackendChatResponse> sendChatMessage({
    required String fileId,
    required String conversationId,
    required String message,
    double conservatism = 0.7,
  }) async {
    final uri = Uri.parse('$baseUrl/api/upload/$fileId/chat/');
    http.Response response;

    try {
      response = await http
          .post(
            uri,
            headers: const {
              'Accept': 'application/json',
              'Content-Type': 'application/json; charset=utf-8',
            },
            body: jsonEncode({
              'conversation_id': conversationId,
              'message': message,
              'conservatism': conservatism.clamp(0.0, 1.0),
            }),
          )
          .timeout(const Duration(seconds: 960));
    } on TimeoutException {
      throw Exception('استغرق المحلل وقتًا أطول من المتوقع. حاول إرسال السؤال مرة أخرى.');
    } catch (e) {
      throw Exception('تعذر الاتصال بخدمة المحادثة: $e');
    }

    Map<String, dynamic> decoded = {};
    try {
      final value = jsonDecode(utf8.decode(response.bodyBytes));
      if (value is Map) {
        decoded = Map<String, dynamic>.from(value);
      }
    } catch (_) {
      // Do not display an unstructured server response as an AI answer.
    }

    if (response.statusCode == 200 && decoded['status'] == 'success') {
      final data = decoded['data'];
      if (data is! Map) {
        throw Exception('استجابة المحلل لا تحتوي على بيانات إجابة صالحة.');
      }
      return BackendChatResponse.fromJson(Map<String, dynamic>.from(data));
    }

    final messageText = decoded['message'] ??
        decoded['error'] ??
        'تعذر إكمال المحادثة. رمز الخادم: ${response.statusCode}';
    throw Exception(messageText.toString());
  }

  /// Get file status: GET /api/upload/<uuid:file_id>/status/
  static Future<Map<String, dynamic>> getFileStatus(String fileId) async {
    final uri = Uri.parse('$baseUrl/api/upload/$fileId/status/');
    final response = await http.get(uri).timeout(const Duration(seconds: 10));
    return jsonDecode(utf8.decode(response.bodyBytes));
  }

  /// Delete uploaded file: DELETE /api/upload/<uuid:file_id>/
  static Future<bool> deleteFile(String fileId) async {
    try {
      final uri = Uri.parse('$baseUrl/api/upload/$fileId/');
      final response = await http
          .delete(uri)
          .timeout(const Duration(seconds: 10));
      return response.statusCode == 200;
    } catch (_) {
      return false;
    }
  }
}
