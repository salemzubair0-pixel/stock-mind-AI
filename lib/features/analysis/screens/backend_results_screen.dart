import 'package:flutter/material.dart';

import '../../../core/models/backend_analysis_result.dart';
import '../../../core/theme/app_theme.dart';

class BackendResultsScreen extends StatelessWidget {
  final BackendAnalysisResult result;

  const BackendResultsScreen({super.key, required this.result});

  Map<String, dynamic> _asMap(Object? value) {
    return value is Map
        ? Map<String, dynamic>.from(value)
        : <String, dynamic>{};
  }

  List<dynamic> _asList(Object? value) {
    return value is List ? value : <dynamic>[];
  }

  String _formatNumber(Object? value) {
    if (value is! num) return 'غير متاح';

    final text = value % 1 == 0
        ? value.toInt().toString()
        : value.toStringAsFixed(2);

    final parts = text.split('.');
    final integerPart = parts.first.replaceAllMapped(
      RegExp(r'\B(?=(\d{3})+(?!\d))'),
      (_) => ',',
    );

    return parts.length > 1 ? '$integerPart.${parts[1]}' : integerPart;
  }

  Widget _section(String title, Widget child) {
    return Container(
      width: double.infinity,
      margin: const EdgeInsets.only(bottom: 16),
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: AppTheme.surface,
        borderRadius: BorderRadius.circular(16),
        border: Border.all(color: AppTheme.border),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            title,
            style: const TextStyle(
              fontSize: 16,
              fontWeight: FontWeight.bold,
              color: AppTheme.textPrimary,
            ),
          ),
          const SizedBox(height: 12),
          child,
        ],
      ),
    );
  }

  Widget _metricCard(String title, String key, IconData icon) {
    final metrics = _asMap(result.analysis['metrics']);
    final metric = _asMap(metrics[key]);
    final value = metric['value'];
    final source = metric['source']?.toString() ?? '';

    final sourceLabel = source == 'unavailable'
        ? 'لا تتوفر بيانات كافية'
        : (source.contains('estimated')
              ? 'قيمة تقديرية'
              : 'حسب البيانات المتاحة');

    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: AppTheme.surface,
        borderRadius: BorderRadius.circular(14),
        border: Border.all(color: AppTheme.border),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Icon(icon, color: AppTheme.primaryDark, size: 23),
          const SizedBox(height: 10),
          Text(
            title,
            style: const TextStyle(fontSize: 12, color: AppTheme.textSecondary),
          ),
          const SizedBox(height: 8),
          Text(
            _formatNumber(value),
            style: const TextStyle(
              fontWeight: FontWeight.bold,
              fontSize: 21,
              color: AppTheme.textPrimary,
            ),
          ),
          const SizedBox(height: 6),
          Text(
            sourceLabel,

            style: const TextStyle(fontSize: 11, color: AppTheme.textSecondary),
          ),
        ],
      ),
    );
  }

  Widget _messageList(
    List<dynamic> items, {
    required String emptyMessage,
    required String titleKey,
    required String messageKey,
  }) {
    if (items.isEmpty) {
      return Text(
        emptyMessage,
        style: const TextStyle(color: AppTheme.textSecondary, fontSize: 13),
      );
    }

    return Column(
      children: items.map((item) {
        final map = _asMap(item);

        final title = map[titleKey]?.toString() ?? item.toString();

        final message = map[messageKey]?.toString() ?? '';

        return Container(
          width: double.infinity,
          padding: const EdgeInsets.symmetric(vertical: 10),
          decoration: BoxDecoration(
            border: Border(bottom: BorderSide(color: AppTheme.border)),
          ),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,

            children: [
              Text(
                title,
                style: const TextStyle(
                  fontWeight: FontWeight.w600,
                  color: AppTheme.textPrimary,
                ),
              ),
              if (message.isNotEmpty) ...[
                const SizedBox(height: 5),
                Text(
                  message,
                  style: const TextStyle(
                    fontSize: 12,
                    height: 1.5,
                    color: AppTheme.textSecondary,
                  ),
                ),
              ],
            ],
          ),
        );
      }).toList(),
    );
  }

  @override
  Widget build(BuildContext context) {
    final analysis = result.analysis;
    final dataset = _asMap(analysis['dataset']);
    final quality = _asMap(analysis['data_quality']);

    final products = _asMap(analysis['top_products']);
    final productItems = _asList(products['items']);

    final anomaly = _asMap(analysis['anomaly_detection']);
    final alerts = _asList(anomaly['alerts']);

    final columns = _asList(result.understanding['columns']);
    final notes = _asList(analysis['notes']);

    final width = MediaQuery.sizeOf(context).width;
    final count = width >= 1000 ? 4 : (width >= 600 ? 2 : 1);

    return Scaffold(
      backgroundColor: AppTheme.background,
      appBar: AppBar(
        title: const Text('نتائج تحليل الملف'),
        backgroundColor: AppTheme.surface,
        foregroundColor: AppTheme.textPrimary,
      ),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(16),
        child: Center(
          child: ConstrainedBox(
            constraints: const BoxConstraints(maxWidth: 1200),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                _section(
                  result.fileName,
                  Text(
                    'عدد الصفوف: ${_formatNumber(dataset['rows'])}'
                    '  |  عدد الأعمدة: '
                    '${_formatNumber(dataset['columns_count'])}',
                    style: const TextStyle(color: AppTheme.textSecondary),
                  ),
                ),

                GridView.count(
                  crossAxisCount: count,
                  shrinkWrap: true,
                  physics: const NeverScrollableScrollPhysics(),
                  crossAxisSpacing: 12,
                  mainAxisSpacing: 12,
                  childAspectRatio: count == 1 ? 2.5 : 1.45,
                  children: [
                    _metricCard(
                      'إجمالي المبيعات',
                      'total_sales',
                      Icons.payments_outlined,
                    ),
                    _metricCard(
                      'إجمالي التكلفة',
                      'total_cost',
                      Icons.price_check_outlined,
                    ),
                    _metricCard('الربح المتاح', 'profit', Icons.trending_up),
                    _metricCard(
                      'كمية المخزون',
                      'total_stock_quantity',
                      Icons.inventory_2_outlined,
                    ),
                  ],
                ),

                const SizedBox(height: 16),

                _section(
                  'جودة البيانات',
                  Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        'نسبة القيم المفقودة: '
                        '${quality['missing_percentage'] ?? 'غير متاح'}%',
                      ),
                      const SizedBox(height: 8),
                      Text(
                        quality['quality_interpretation']?.toString() ??
                            'لا توجد ملاحظات متاحة.',
                        style: const TextStyle(height: 1.5),
                      ),
                    ],
                  ),
                ),

                _section(
                  'الأعمدة التي فهمها النظام',
                  _messageList(
                    columns,
                    emptyMessage: 'لم تُرجع خدمة الفهم أعمدة.',
                    titleKey: 'name',
                    messageKey: 'meaning',
                  ),
                ),

                _section(
                  'أفضل المنتجات',

                  Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      if (productItems.isEmpty)
                        Text(
                          products['message']?.toString() ??
                              'لا تتوفر بيانات كافية لترتيب المنتجات.',
                          style: const TextStyle(color: AppTheme.textSecondary),
                        )
                      else
                        ...productItems.map((item) {
                          final product = _asMap(item);

                          return ListTile(
                            contentPadding: EdgeInsets.zero,
                            title: Text(
                              product['product']?.toString() ??
                                  'منتج غير معروف',
                            ),
                            subtitle: Text(
                              'الكمية: ${_formatNumber(product['quantity_sold'])}',
                            ),
                            trailing: Text(
                              _formatNumber(product['sales_amount']),
                              style: const TextStyle(
                                fontWeight: FontWeight.bold,
                              ),
                            ),
                          );
                        }),
                    ],
                  ),
                ),

                _section(
                  'التنبيهات',
                  _messageList(
                    alerts,
                    emptyMessage: 'لم يُرجع التحليل أي تنبيهات.',
                    titleKey: 'title',
                    messageKey: 'message',
                  ),
                ),

                _section(
                  'ملاحظات التحليل',
                  Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: notes.isEmpty
                        ? [const Text('لا توجد ملاحظات إضافية.')]
                        : notes.map((note) {
                            final text = note is Map
                                ? (note['message'] ??
                                          note['text'] ??
                                          note['title'] ??
                                          note)
                                      .toString()
                                : note.toString();

                            return Padding(
                              padding: const EdgeInsets.only(bottom: 8),
                              child: Text(
                                '• $text',
                                style: const TextStyle(height: 1.5),
                              ),
                            );
                          }).toList(),
                  ),
                ),

                Text(
                  'معرّف الملف: ${result.fileId}',
                  textAlign: TextAlign.center,
                  style: const TextStyle(
                    fontSize: 11,
                    color: AppTheme.textSecondary,
                  ),
                ),

                const SizedBox(height: 24),
              ],
            ),
          ),
        ),
      ),
    );
  }
}
