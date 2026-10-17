import 'package:flutter/material.dart';
import '../../../core/models/analysis_result_model.dart';
import '../../../core/theme/app_theme.dart';

class KpiMetricsGrid extends StatelessWidget {
  final AnalysisResultModel result;

  const KpiMetricsGrid({
    super.key,
    required this.result,
  });

  @override
  Widget build(BuildContext context) {
    final width = MediaQuery.sizeOf(context).width;
    final isMobile = width < 768;

    // Get primary numeric column if any
    String financialTitle = 'إجمالي الخلايا المفحوصة';
    String financialValue = '${result.totalRows * result.totalColumns} خلية';
    String financialSubtitle = 'فحص شامل لكافة الحقول';

    if (result.numericSummaries.isNotEmpty) {
      final firstNum = result.numericSummaries.entries.first;
      financialTitle = 'إجمالي ${firstNum.key}';
      financialValue = firstNum.value.formattedSum;
      financialSubtitle = 'متوسط: ${firstNum.value.formattedAverage}';
    }

    final numericColsCount = result.columnTypes.values.where((t) => t == 'numeric').length;
    final categoryColsCount = result.columnTypes.values.where((t) => t == 'category').length;
    final dateColsCount = result.columnTypes.values.where((t) => t == 'date').length;

    final cards = [
      _buildCard(
        title: 'إجمالي السجلات',
        value: '${result.totalRows} سجل',
        subtitle: 'تمت قراءتها ومعالجتها',
        icon: Icons.format_list_numbered,
        iconColor: AppTheme.primary,
        iconBg: AppTheme.primaryBg,
      ),
      _buildCard(
        title: 'الأعمدة المكتشفة',
        value: '${result.totalColumns} عمود',
        subtitle: '$numericColsCount أرقام • $categoryColsCount فئات • $dateColsCount تواريخ',
        icon: Icons.view_column_outlined,
        iconColor: Colors.blue.shade700,
        iconBg: Colors.blue.shade50,
      ),
      _buildCard(
        title: 'نقاء واكتمال البيانات',
        value: '${result.dataHealthPercentage.toStringAsFixed(1)}%',
        subtitle: result.dataHealthPercentage >= 95 ? 'جودة مثالية ونظيفة' : 'يوجد حقول تحتاج تدقيق',
        icon: Icons.health_and_safety_outlined,
        iconColor: AppTheme.success,
        iconBg: AppTheme.successBg,
      ),
      _buildCard(
        title: financialTitle,
        value: financialValue,
        subtitle: financialSubtitle,
        icon: Icons.monetization_on_outlined,
        iconColor: Colors.amber.shade800,
        iconBg: Colors.amber.shade50,
      ),
    ];

    if (isMobile) {
      return GridView.count(
        shrinkWrap: true,
        physics: const NeverScrollableScrollPhysics(),
        crossAxisCount: 2,
        mainAxisSpacing: 12,
        crossAxisSpacing: 12,
        childAspectRatio: 1.25,
        children: cards,
      );
    }

    return Row(
      children: [
        for (int i = 0; i < cards.length; i++) ...[
          Expanded(child: cards[i]),
          if (i < cards.length - 1) const SizedBox(width: 16),
        ],
      ],
    );
  }

  Widget _buildCard({
    required String title,
    required String value,
    required String subtitle,
    required IconData icon,
    required Color iconColor,
    required Color iconBg,
  }) {
    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: AppTheme.surface,
        borderRadius: BorderRadius.circular(18),
        border: Border.all(color: AppTheme.border),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withValues(alpha: 0.02),
            blurRadius: 10,
            offset: const Offset(0, 4),
          ),
        ],
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          Row(
            children: [
              Expanded(
                child: Text(
                  title,
                  style: const TextStyle(
                    fontSize: 12,
                    fontWeight: FontWeight.w600,
                    color: AppTheme.textSecondary,
                  ),
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                ),
              ),
              const SizedBox(width: 8),
              Container(
                width: 32,
                height: 32,
                decoration: BoxDecoration(
                  color: iconBg,
                  borderRadius: BorderRadius.circular(8),
                ),
                child: Icon(icon, color: iconColor, size: 18),
              ),
            ],
          ),
          const SizedBox(height: 8),
          Text(
            value,
            style: const TextStyle(
              fontSize: 18,
              fontWeight: FontWeight.bold,
              color: AppTheme.textPrimary,
            ),
            maxLines: 1,
            overflow: TextOverflow.ellipsis,
          ),
          const SizedBox(height: 4),
          Text(
            subtitle,
            style: const TextStyle(
              fontSize: 10,
              color: AppTheme.textSecondary,
            ),
            maxLines: 1,
            overflow: TextOverflow.ellipsis,
          ),
        ],
      ),
    );
  }
}
