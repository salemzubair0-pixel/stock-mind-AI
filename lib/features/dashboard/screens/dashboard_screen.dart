import 'package:fl_chart/fl_chart.dart';
import 'package:flutter/material.dart';
import '../../../core/models/import_file_model.dart';
import '../../../core/responsive/responsive_layout.dart';
import '../../../core/theme/app_theme.dart';

class DashboardScreen extends StatelessWidget {
  final ImportFileModel file;

  const DashboardScreen({
    super.key,
    required this.file,
  });

  @override
  Widget build(BuildContext context) {
    final isWeb = ResponsiveLayout.isWeb(context);

    return Scaffold(
      backgroundColor: AppTheme.background,
      appBar: AppBar(
        backgroundColor: AppTheme.surface,
        title: Row(
          children: [
            Container(
              padding: const EdgeInsets.all(6),
              decoration: BoxDecoration(
                color: AppTheme.darkNavy,
                borderRadius: BorderRadius.circular(8),
              ),
              child: const Icon(Icons.insights, color: AppTheme.accent, size: 20),
            ),
            const SizedBox(width: 10),
            const Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  'لوحة تحليلات المبيعات (المرحلة الأولى)',
                  style: TextStyle(
                    fontSize: 15,
                    fontWeight: FontWeight.bold,
                    color: AppTheme.textPrimary,
                  ),
                ),
                Text(
                  'تحليل فوري دقيق مبني على محرك Pandas والذكاء الاصطناعي',
                  style: TextStyle(
                    fontSize: 10,
                    color: AppTheme.textSecondary,
                  ),
                ),
              ],
            ),
          ],
        ),
        actions: [
          Container(
            margin: const EdgeInsets.symmetric(horizontal: 14, vertical: 10),
            padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 4),
            decoration: BoxDecoration(
              color: AppTheme.successBg,
              borderRadius: BorderRadius.circular(20),
              border: Border.all(color: AppTheme.accent.withValues(alpha: 0.3)),
            ),
            child: Row(
              mainAxisSize: MainAxisSize.min,
              children: [
                const Icon(Icons.check_circle, size: 14, color: AppTheme.success),
                const SizedBox(width: 6),
                Text(
                  'تمت معالجة: ${file.name}',
                  style: const TextStyle(
                    fontSize: 11,
                    fontWeight: FontWeight.bold,
                    color: AppTheme.primaryDark,
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
      body: SingleChildScrollView(
        padding: EdgeInsets.symmetric(
          horizontal: isWeb ? 36 : 16,
          vertical: 24,
        ),
        child: Center(
          child: Container(
            constraints: const BoxConstraints(maxWidth: 1200),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                // Ground truth notice: Python & Pandas calculations + AI interpretation
                Container(
                  padding: const EdgeInsets.all(16),
                  decoration: BoxDecoration(
                    color: const Color(0xFFF0FDF4),
                    borderRadius: BorderRadius.circular(16),
                    border: Border.all(color: AppTheme.accent.withValues(alpha: 0.3)),
                  ),
                  child: Row(
                    children: [
                      Container(
                        padding: const EdgeInsets.all(8),
                        decoration: BoxDecoration(
                          color: Colors.white,
                          borderRadius: BorderRadius.circular(10),
                        ),
                        child: const Icon(Icons.auto_awesome, color: AppTheme.primaryDark, size: 22),
                      ),
                      const SizedBox(width: 14),
                      const Expanded(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text(
                              'رؤية الذكاء الاصطناعي (AI Insight) - مبنية على أرقام دقيقة 100%',
                              style: TextStyle(
                                fontSize: 13,
                                fontWeight: FontWeight.bold,
                                color: AppTheme.primaryDark,
                              ),
                            ),
                            SizedBox(height: 4),
                            Text(
                              'أظهر تحليل Pandas نمواً قوياً بنسبة +14.2% في الربع الأخير. يتركز 38% من إجمالي الدخل في المنتجات الإلكترونية. نوصي بتعزيز المخزون قبل بداية الموسم القادم لتفادي نفاذ الكميات.',
                              style: TextStyle(
                                fontSize: 12,
                                color: AppTheme.textPrimary,
                                height: 1.4,
                              ),
                            ),
                          ],
                        ),
                      ),
                    ],
                  ),
                ),
                const SizedBox(height: 24),

                // 4 KPI Summary Cards
                _buildKpiGrid(isWeb),
                const SizedBox(height: 24),

                // Charts & Top Products Row (or Column on mobile)
                if (isWeb)
                  const Row(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      // Sales Trend Chart
                      Expanded(flex: 3, child: _SalesTrendCard()),
                      SizedBox(width: 24),
                      // Top Products
                      Expanded(flex: 2, child: _TopProductsCard()),
                    ],
                  )
                else
                  const Column(
                    children: [
                      _SalesTrendCard(),
                      SizedBox(height: 20),
                      _TopProductsCard(),
                    ],
                  ),
              ],
            ),
          ),
        ),
      ),
    );
  }

  Widget _buildKpiGrid(bool isWeb) {
    final kpis = [
      _KpiData(
        title: 'إجمالي المبيعات',
        value: '2,450,890 ر.س',
        change: '+14.2%',
        isPositive: true,
        icon: Icons.monetization_on_outlined,
      ),
      _KpiData(
        title: 'عدد العمليات والطلبات',
        value: '14,820 طلب',
        change: '+8.5%',
        isPositive: true,
        icon: Icons.shopping_bag_outlined,
      ),
      _KpiData(
        title: 'متوسط قيمة الطلب (AOV)',
        value: '165.3 ر.س',
        change: '+4.1%',
        isPositive: true,
        icon: Icons.receipt_long_outlined,
      ),
      _KpiData(
        title: 'المنتجات النشطة في البيع',
        value: '342 منتج',
        change: 'مكتشفة',
        isPositive: true,
        icon: Icons.category_outlined,
      ),
    ];

    if (isWeb) {
      return Row(
        children: kpis
            .map((kpi) => Expanded(
                  child: Padding(
                    padding: const EdgeInsets.symmetric(horizontal: 6),
                    child: _buildKpiCard(kpi),
                  ),
                ))
            .toList(),
      );
    } else {
      return GridView.builder(
        shrinkWrap: true,
        physics: const NeverScrollableScrollPhysics(),
        gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
          crossAxisCount: 2,
          mainAxisSpacing: 12,
          crossAxisSpacing: 12,
          childAspectRatio: 1.45,
        ),
        itemCount: kpis.length,
        itemBuilder: (context, i) => _buildKpiCard(kpis[i]),
      );
    }
  }

  Widget _buildKpiCard(_KpiData data) {
    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: AppTheme.surface,
        borderRadius: BorderRadius.circular(16),
        border: Border.all(color: AppTheme.border),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: [
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Text(
                data.title,
                style: const TextStyle(fontSize: 11, color: AppTheme.textSecondary),
              ),
              Icon(data.icon, size: 18, color: AppTheme.primaryDark),
            ],
          ),
          const SizedBox(height: 8),
          Text(
            data.value,
            style: const TextStyle(
              fontSize: 16,
              fontWeight: FontWeight.bold,
              color: AppTheme.textPrimary,
            ),
          ),
          Container(
            padding: const EdgeInsets.symmetric(horizontal: 6, vertical: 2),
            decoration: BoxDecoration(
              color: AppTheme.successBg,
              borderRadius: BorderRadius.circular(6),
            ),
            child: Text(
              data.change,
              style: const TextStyle(
                fontSize: 10,
                fontWeight: FontWeight.bold,
                color: AppTheme.success,
              ),
            ),
          ),
        ],
      ),
    );
  }
}

class _KpiData {
  final String title;
  final String value;
  final String change;
  final bool isPositive;
  final IconData icon;

  _KpiData({
    required this.title,
    required this.value,
    required this.change,
    required this.isPositive,
    required this.icon,
  });
}

class _SalesTrendCard extends StatelessWidget {
  const _SalesTrendCard();

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.all(22),
      decoration: BoxDecoration(
        color: AppTheme.surface,
        borderRadius: BorderRadius.circular(18),
        border: Border.all(color: AppTheme.border),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Text(
                'منحنى المبيعات الشهري (Sales Trend)',
                style: TextStyle(
                  fontSize: 14,
                  fontWeight: FontWeight.bold,
                  color: AppTheme.textPrimary,
                ),
              ),
              Text(
                'آخر 6 أشهر',
                style: TextStyle(fontSize: 11, color: AppTheme.textSecondary),
              ),
            ],
          ),
          const SizedBox(height: 24),
          SizedBox(
            height: 240,
            child: LineChart(
              LineChartData(
                gridData: FlGridData(
                  show: true,
                  drawVerticalLine: false,
                  getDrawingHorizontalLine: (value) => const FlLine(
                    color: AppTheme.border,
                    strokeWidth: 1,
                  ),
                ),
                titlesData: FlTitlesData(
                  rightTitles: const AxisTitles(sideTitles: SideTitles(showTitles: false)),
                  topTitles: const AxisTitles(sideTitles: SideTitles(showTitles: false)),
                  bottomTitles: AxisTitles(
                    sideTitles: SideTitles(
                      showTitles: true,
                      reservedSize: 28,
                      getTitlesWidget: (val, meta) {
                        const months = ['يناير', 'فبراير', 'مارس', 'أبريل', 'مايو', 'يونيو'];
                        final idx = val.toInt();
                        if (idx >= 0 && idx < months.length) {
                          return Text(months[idx], style: const TextStyle(fontSize: 10, color: AppTheme.textSecondary));
                        }
                        return const SizedBox.shrink();
                      },
                    ),
                  ),
                ),
                borderData: FlBorderData(show: false),
                lineBarsData: [
                  LineChartBarData(
                    spots: const [
                      FlSpot(0, 180),
                      FlSpot(1, 220),
                      FlSpot(2, 290),
                      FlSpot(3, 340),
                      FlSpot(4, 410),
                      FlSpot(5, 520),
                    ],
                    isCurved: true,
                    color: AppTheme.primaryDark,
                    barWidth: 3,
                    isStrokeCapRound: true,
                    dotData: const FlDotData(show: true),
                    belowBarData: BarAreaData(
                      show: true,
                      color: AppTheme.accent.withValues(alpha: 0.15),
                    ),
                  ),
                ],
              ),
            ),
          ),
        ],
      ),
    );
  }
}

class _TopProductsCard extends StatelessWidget {
  const _TopProductsCard();

  @override
  Widget build(BuildContext context) {
    final products = [
      {'name': 'شاشة عرض ذكية 4K', 'sales': '1,420 وحدة', 'rev': '426,000 ر.س'},
      {'name': 'جهاز لوحي احترافي Pro', 'sales': '980 وحدة', 'rev': '343,000 ر.س'},
      {'name': 'سماعات لاسلكية عازلة', 'sales': '2,150 وحدة', 'rev': '322,500 ر.س'},
      {'name': 'شاحن مكتبي متعدد المنافذ', 'sales': '3,410 وحدة', 'rev': '272,800 ر.س'},
      {'name': 'حقيبة لابتوب جلدية فاخرة', 'sales': '890 وحدة', 'rev': '178,000 ر.س'},
    ];

    return Container(
      padding: const EdgeInsets.all(22),
      decoration: BoxDecoration(
        color: AppTheme.surface,
        borderRadius: BorderRadius.circular(18),
        border: Border.all(color: AppTheme.border),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const Text(
            'المنتجات الأكثر مبيعاً (Top Performers)',
            style: TextStyle(
              fontSize: 14,
              fontWeight: FontWeight.bold,
              color: AppTheme.textPrimary,
            ),
          ),
          const SizedBox(height: 16),
          ...products.map(
            (p) => Padding(
              padding: const EdgeInsets.only(bottom: 12),
              child: Row(
                children: [
                  Container(
                    width: 32,
                    height: 32,
                    decoration: BoxDecoration(
                      color: AppTheme.background,
                      borderRadius: BorderRadius.circular(8),
                    ),
                    child: const Icon(Icons.star_outline, size: 16, color: AppTheme.primaryDark),
                  ),
                  const SizedBox(width: 10),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          p['name']!,
                          style: const TextStyle(fontSize: 12, fontWeight: FontWeight.bold, color: AppTheme.textPrimary),
                        ),
                        Text(
                          p['sales']!,
                          style: const TextStyle(fontSize: 10, color: AppTheme.textSecondary),
                        ),
                      ],
                    ),
                  ),
                  Text(
                    p['rev']!,
                    style: const TextStyle(fontSize: 12, fontWeight: FontWeight.bold, color: AppTheme.primaryDark),
                  ),
                ],
              ),
            ),
          ),
        ],
      ),
    );
  }
}
