import 'package:flutter_test/flutter_test.dart';
import 'package:stockmind_ai/core/services/backend_api_service.dart';
import 'package:stockmind_ai/core/services/device_file_scanner.dart';

void main() {
  group('Backend and Scanner Tests', () {
    test('BackendApiService parses upload response correctly', () {
      final jsonSample = {
        "status": "success",
        "message": "تم رفع الملف وقراءته بنجاح.",
        "data": {
          "file_id": "c9a60001-cd74-4c70-818a-2d0cff9f8b62",
          "filename": "sales_data.xlsx",
          "extension": "xlsx",
          "size": 152520,
          "rows": 120,
          "columns_count": 8,
          "status": "uploaded"
        }
      };

      final data = BackendUploadData.fromJson(jsonSample['data'] as Map<String, dynamic>);
      expect(data.fileId, 'c9a60001-cd74-4c70-818a-2d0cff9f8b62');
      expect(data.filename, 'sales_data.xlsx');
      expect(data.rows, 120);
      expect(data.columnsCount, 8);
    });

    test('BackendApiService defaultBaseUrl points to live Render server', () {
      expect(BackendApiService.defaultBaseUrl, 'https://stockmind-2xhe.onrender.com');
    });

    test('BackendUnderstandingResult parses understanding payload', () {
      final jsonSample = {
        "status": "success",
        "message": "تم فهم أعمدة الملف بنجاح.",
        "data": {
          "file_id": "c9a60001-cd74-4c70-818a-2d0cff9f8b62",
          "filename": "sales_data.xlsx",
          "understanding": {
            "summary": "ملف مبيعات تجاري سنوي",
            "columns": ["المنتج", "المبيعات", "المنطقة"]
          }
        }
      };

      final res = BackendUnderstandingResult.fromJson(jsonSample['data'] as Map<String, dynamic>);
      expect(res.fileId, 'c9a60001-cd74-4c70-818a-2d0cff9f8b62');
      expect(res.extractedInsights.isNotEmpty, true);
    });

    test('DeviceFileScanner decodes URL-encoded Arabic file names properly', () {
      final encodedName = '%D8%A8%D9%8A%D8%A7%D9%86%D8%A7%D8%AA_%D8%A7%D9%84%D9%85%D8%A8%D9%8A%D8%B9%D8%A7%D8%AA.xlsx';
      final clean = DeviceFileScanner.cleanFileName(encodedName);
      expect(clean, 'بيانات_المبيعات.xlsx');
    });
  });
}
