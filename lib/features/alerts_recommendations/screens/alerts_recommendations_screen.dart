import 'package:flutter/material.dart';
import '../widgets/alerts_recommendations_content.dart';

/// Standalone host for the alerts screen.
/// The embedded dashboard passes the current analysis map; when opened without
/// an analysis response, the content intentionally shows an informative empty state.
class AlertsRecommendationsScreen extends StatelessWidget {
  final String fileName;
  final String analysisDate;
  final Map<String, dynamic>? analysis;
  final bool isEmbedded;
  final VoidCallback? onBackToDashboard;
  final ValueChanged<String>? onNavSelected;

  const AlertsRecommendationsScreen({
    super.key,
    this.fileName = 'ملف التحليل',
    this.analysisDate = 'نتائج التحليل الحالية',
    this.analysis,
    this.isEmbedded = false,
    this.onBackToDashboard,
    this.onNavSelected,
  });

  @override
  Widget build(BuildContext context) {
    final content = Directionality(
      textDirection: TextDirection.rtl,
      child: AlertsRecommendationsContent(
        fileName: fileName,
        analysisDate: analysisDate,
        analysis: analysis,
      ),
    );

    if (isEmbedded) {
      return Material(color: Colors.transparent, child: content);
    }

    return Scaffold(
      backgroundColor: const Color(0xFFF8F9FF),
      appBar: AppBar(
        backgroundColor: Colors.white,
        foregroundColor: const Color(0xFF0B1C30),
        elevation: 0,
        title: const Text(
          'التنبيهات والتوصيات',
          style: TextStyle(fontSize: 16, fontWeight: FontWeight.bold),
        ),
        leading: IconButton(
          tooltip: 'العودة',
          icon: const Icon(Icons.arrow_forward_rounded),
          onPressed: onBackToDashboard ?? () => Navigator.of(context).maybePop(),
        ),
      ),
      body: content,
    );
  }
}
