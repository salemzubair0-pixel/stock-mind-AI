import 'dart:math' as math;
import 'package:flutter/material.dart';
import '../../../core/models/analysis_result_model.dart';
import '../models/dashboard_chart_data.dart';
import 'stockmind_logo_icon.dart';

/// Full Mobile Dashboard Screen / معرض الرسوم البيانية (18 Visual Models)
/// Represents real data dynamically from [AnalysisResultModel] with 18 distinct charts.
class ChartGalleryDashboard extends StatefulWidget {
  final AnalysisResultModel? result;
  final VoidCallback? onBack;
  final VoidCallback? onImportNewFile;

  const ChartGalleryDashboard({
    super.key,
    this.result,
    this.onBack,
    this.onImportNewFile,
  });

  @override
  State<ChartGalleryDashboard> createState() => _ChartGalleryDashboardState();
}

class _ChartGalleryDashboardState extends State<ChartGalleryDashboard> {
  // Selected category filter: 'all', 'time', 'compare', 'share', 'rel', 'advanced'
  String _selectedCategory = 'all';

  // Bottom Navigation current tab index
  int _currentNavIndex = 0;

  // Sales Trend chart period: 'monthly' vs 'weekly'
  String _trendPeriod = 'monthly';

  late DashboardChartData _data;

  final List<_CategoryFilterItem> _categories = const [
    _CategoryFilterItem(id: 'all', label: 'الكل (18)'),
    _CategoryFilterItem(id: 'time', label: 'الزمنية'),
    _CategoryFilterItem(id: 'compare', label: 'المقارنة'),
    _CategoryFilterItem(id: 'share', label: 'المساهمة'),
    _CategoryFilterItem(id: 'rel', label: 'العلاقات'),
    _CategoryFilterItem(id: 'advanced', label: 'المتقدمة'),
  ];

  @override
  void initState() {
    super.initState();
    _data = DashboardChartData.fromResult(widget.result);
  }

  @override
  void didUpdateWidget(covariant ChartGalleryDashboard oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (oldWidget.result != widget.result) {
      _data = DashboardChartData.fromResult(widget.result);
    }
  }

  @override
  Widget build(BuildContext context) {
    return Directionality(
      textDirection: TextDirection.rtl,
      child: Container(
        color: const Color(0xFFF8F9FF),
        child: Column(
          children: [
            // Fixed App Header
            _buildHeader(),

            // Scrollable Content
            Expanded(
              child: SingleChildScrollView(
                physics: const BouncingScrollPhysics(),
                padding: const EdgeInsets.only(bottom: 24),
                child: Padding(
                  padding: const EdgeInsets.symmetric(horizontal: 16),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.stretch,
                    children: [
                      const SizedBox(height: 12),
                      // 1. Compact Mobile Header Section (لوحة نتائج التحليل)
                      _buildResultsOverviewHeader(),
                      const SizedBox(height: 12),

                      // 2. 2x2 KPIs Grid
                      _buildKpisGrid(),
                      const SizedBox(height: 12),

                      // 3. Sales Trend Chart (الشكل المرفق)
                      _buildSalesTrendCard(),
                      const SizedBox(height: 20),

                      // 4. Section Header: 18 Dashboard Models (معرض الرسوم البيانية)
                      _buildGallerySectionHeader(),
                      const SizedBox(height: 12),

                      // Interactive Filter Chips
                      _buildFilterChips(),
                      const SizedBox(height: 16),

                      // 18 Visual Chart Cards (Filtered by category)
                      ..._buildFilteredCards(),
                      const SizedBox(height: 20),

                      // 5. Top Performing Products Section (أفضل المنتجات أداءً)
                      _buildTopPerformingProductsSection(),
                      const SizedBox(height: 12),

                      // 6. Inventory Overview Card (نظرة عامة على المخزون)
                      _buildInventoryOverviewCard(),
                      const SizedBox(height: 12),

                      // 7. AI Alerts & Recommendations (تنبيهات وتوصيات الذكاء الاصطناعي)
                      _buildAiAlertsRecommendationsCard(),
                      const SizedBox(height: 12),

                      // 8. Data Quality Summary (ملخص جودة البيانات)
                      _buildDataQualitySummaryCard(),
                      const SizedBox(height: 16),

                      // 9. Bottom Action Button (رفع ملف جديد / تحليل آخر)
                      _buildBottomActionCard(),
                      const SizedBox(height: 16),

                      // 10. AI Custom Generation Banner
                      _buildAiHelperBanner(),
                    ],
                  ),
                ),
              ),
            ),

            // Fixed Bottom Navigation Bar
            _buildBottomNavBar(),
          ],
        ),
      ),
    );
  }

  // ==========================================
  // Header
  // ==========================================

  Widget _buildHeader() {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 10),
      decoration: BoxDecoration(
        color: Colors.white.withValues(alpha: 0.95),
        border: const Border(
          bottom: BorderSide(color: Color(0xFFE2E8F0), width: 1),
        ),
        boxShadow: [
          BoxShadow(
            color: const Color(0xFF0B1C30).withValues(alpha: 0.04),
            blurRadius: 8,
            offset: const Offset(0, 1),
          ),
        ],
      ),
      child: SafeArea(
        bottom: false,
        child: Directionality(
          textDirection: TextDirection.rtl,
          child: Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              // Menu + Brand Logo & Title
              Expanded(
                child: Row(
                  children: [
                    IconButton(
                      icon: const Icon(Icons.menu, size: 24, color: Color(0xFF3E4947)),
                      onPressed: () {},
                      tooltip: 'القائمة الرئيسية',
                      padding: EdgeInsets.zero,
                      constraints: const BoxConstraints(minWidth: 36, minHeight: 36),
                    ),
                    const SizedBox(width: 8),
                    const StockMindLogoIcon(size: 32, borderRadius: 8),
                    const SizedBox(width: 8),
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        mainAxisSize: MainAxisSize.min,
                        children: const [
                          Text(
                            'StockMind AI',
                            maxLines: 1,
                            overflow: TextOverflow.ellipsis,
                            style: TextStyle(
                              color: Color(0xFF0B1C30),
                              fontWeight: FontWeight.bold,
                              fontSize: 15,
                              height: 1.2,
                            ),
                          ),
                          Text(
                            'Overview',
                            maxLines: 1,
                            overflow: TextOverflow.ellipsis,
                            style: TextStyle(
                              color: Color(0xFF64748B),
                              fontWeight: FontWeight.w500,
                              fontSize: 11,
                              height: 1.1,
                            ),
                          ),
                        ],
                      ),
                    ),
                  ],
                ),
              ),
              const SizedBox(width: 8),

              // Status Badge & Avatar
              Row(
                mainAxisSize: MainAxisSize.min,
                children: [
                  Container(
                    padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
                    decoration: BoxDecoration(
                      color: const Color(0xFF6FFBBE).withValues(alpha: 0.4),
                      borderRadius: BorderRadius.circular(16),
                    ),
                    child: Row(
                      mainAxisSize: MainAxisSize.min,
                      children: const [
                        Icon(Icons.circle, size: 8, color: Color(0xFF006C49)),
                        SizedBox(width: 5),
                        Text(
                          'اكتمل التحليل',
                          style: TextStyle(
                            fontSize: 11,
                            fontWeight: FontWeight.bold,
                            color: Color(0xFF005236),
                          ),
                        ),
                      ],
                    ),
                  ),
                  const SizedBox(width: 8),
                  Container(
                    width: 32,
                    height: 32,
                    decoration: const BoxDecoration(
                      color: Color(0xFF005C55),
                      shape: BoxShape.circle,
                    ),
                    child: const Icon(Icons.person, color: Colors.white, size: 18),
                  ),
                ],
              ),
            ],
          ),
        ),
      ),
    );
  }

  // ==========================================
  // 1. Results Overview Header Section
  // ==========================================

  Widget _buildResultsOverviewHeader() {
    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(16),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withValues(alpha: 0.03),
            blurRadius: 8,
            offset: const Offset(0, 2),
          ),
        ],
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: const [
                    Text(
                      'لوحة نتائج التحليل',
                      style: TextStyle(
                        fontSize: 20,
                        fontWeight: FontWeight.bold,
                        color: Color(0xFF0B1C30),
                        letterSpacing: -0.5,
                      ),
                    ),
                    SizedBox(height: 2),
                    Text(
                      'نظرة شاملة على أداء المبيعات والتوصيات الذكية',
                      style: TextStyle(
                        fontSize: 12,
                        color: Color(0xFF64748B),
                      ),
                    ),
                  ],
                ),
              ),
              Container(
                width: 38,
                height: 38,
                decoration: BoxDecoration(
                  color: const Color(0xFFE5EEFF),
                  borderRadius: BorderRadius.circular(10),
                ),
                child: const Icon(Icons.analytics_outlined, size: 20, color: Color(0xFF005C55)),
              ),
            ],
          ),
          const SizedBox(height: 12),
          // Metadata Chips
          Wrap(
            spacing: 8,
            runSpacing: 8,
            children: [
              Container(
                constraints: const BoxConstraints(maxWidth: 270),
                padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
                decoration: BoxDecoration(
                  color: const Color(0xFF6FFBBE).withValues(alpha: 0.3),
                  borderRadius: BorderRadius.circular(16),
                ),
                child: Row(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    const Icon(Icons.check_circle, size: 14, color: Color(0xFF006C49)),
                    const SizedBox(width: 4),
                    Flexible(
                      child: Text(
                        '${_data.fileName} • اكتمل التحليل',
                        overflow: TextOverflow.ellipsis,
                        style: const TextStyle(
                          fontSize: 11,
                          fontWeight: FontWeight.bold,
                          color: Color(0xFF005236),
                        ),
                      ),
                    ),
                  ],
                ),
              ),
              Container(
                constraints: const BoxConstraints(maxWidth: 270),
                padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
                decoration: BoxDecoration(
                  color: const Color(0xFFE5EEFF),
                  borderRadius: BorderRadius.circular(16),
                ),
                child: Row(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    const Icon(Icons.calendar_today, size: 14, color: Color(0xFF3E4947)),
                    const SizedBox(width: 4),
                    Flexible(
                      child: Text(
                        _data.dateRangeFormatted,
                        overflow: TextOverflow.ellipsis,
                        style: const TextStyle(
                          fontSize: 11,
                          fontWeight: FontWeight.w500,
                          color: Color(0xFF3E4947),
                        ),
                      ),
                    ),
                  ],
                ),
              ),
            ],
          ),
          const SizedBox(height: 12),
          // Action Buttons
          Row(
            children: [
              Expanded(
                child: ElevatedButton.icon(
                  onPressed: widget.onImportNewFile ?? widget.onBack,
                  icon: const Icon(Icons.add, size: 18, color: Colors.white),
                  label: const Text(
                    'تحليل جديد',
                    style: TextStyle(
                      fontSize: 13,
                      fontWeight: FontWeight.bold,
                      color: Colors.white,
                    ),
                  ),
                  style: ElevatedButton.styleFrom(
                    backgroundColor: const Color(0xFF005C55),
                    elevation: 0,
                    shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
                    minimumSize: const Size.fromHeight(42),
                  ),
                ),
              ),
              const SizedBox(width: 8),
              Expanded(
                child: OutlinedButton.icon(
                  onPressed: () {
                    ScaffoldMessenger.of(context).showSnackBar(
                      const SnackBar(
                        content: Text('جاري تجهيز وتصدير التقرير...'),
                        backgroundColor: Color(0xFF005C55),
                      ),
                    );
                  },
                  icon: const Icon(Icons.ios_share, size: 18, color: Color(0xFF0B1C30)),
                  label: const Text(
                    'تصدير التقرير',
                    style: TextStyle(
                      fontSize: 13,
                      fontWeight: FontWeight.bold,
                      color: Color(0xFF0B1C30),
                    ),
                  ),
                  style: OutlinedButton.styleFrom(
                    backgroundColor: const Color(0xFFE5EEFF),
                    side: BorderSide.none,
                    shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
                    minimumSize: const Size.fromHeight(42),
                  ),
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }

  // ==========================================
  // 2. 2x2 KPIs Grid
  // ==========================================

  Widget _buildKpisGrid() {
    return Column(
      children: [
        Row(
          children: [
            Expanded(
              child: _buildKpiCard(
                title: 'إجمالي المبيعات',
                icon: Icons.payments_outlined,
                value: _data.kpiTotalSalesFormatted,
                unit: ' ر.س',
                badge: Row(
                  mainAxisSize: MainAxisSize.min,
                  children: const [
                    Icon(Icons.arrow_upward, size: 13, color: Color(0xFF006C49)),
                    SizedBox(width: 2),
                    Text('+14.2%', style: TextStyle(fontSize: 11, fontWeight: FontWeight.bold, color: Color(0xFF006C49))),
                  ],
                ),
                badgeColor: const Color(0xFF6FFBBE).withValues(alpha: 0.4),
              ),
            ),
            const SizedBox(width: 10),
            Expanded(
              child: _buildKpiCard(
                title: 'الكمية المباعة',
                icon: Icons.shopping_bag_outlined,
                value: _data.kpiQuantitySoldFormatted,
                unit: ' قطعة',
                subtextRow: Row(
                  mainAxisSize: MainAxisSize.min,
                  children: const [
                    Icon(Icons.trending_up, size: 13, color: Color(0xFF64748B)),
                    SizedBox(width: 3),
                    Flexible(
                      child: Text(
                        'معدل تصاعدي',
                        overflow: TextOverflow.ellipsis,
                        style: TextStyle(fontSize: 11, color: Color(0xFF64748B)),
                      ),
                    ),
                  ],
                ),
              ),
            ),
          ],
        ),
        const SizedBox(height: 10),
        Row(
          children: [
            Expanded(
              child: _buildKpiCard(
                title: 'مجمل الربح',
                icon: Icons.account_balance_wallet_outlined,
                value: _data.kpiGrossProfitFormatted,
                unit: ' ر.س',
                subtext: 'هامش ربح تقديري',
              ),
            ),
            const SizedBox(width: 10),
            Expanded(
              child: _buildKpiCard(
                title: 'هامش مجمل الربح',
                icon: Icons.percent,
                value: _data.kpiGrossMarginFormatted,
                badge: Row(
                  mainAxisSize: MainAxisSize.min,
                  children: const [
                    Icon(Icons.verified, size: 13, color: Color(0xFF006C49)),
                    SizedBox(width: 2),
                    Text('ضمن الهدف', style: TextStyle(fontSize: 11, fontWeight: FontWeight.bold, color: Color(0xFF006C49))),
                  ],
                ),
                badgeColor: const Color(0xFF6FFBBE).withValues(alpha: 0.4),
              ),
            ),
          ],
        ),
      ],
    );
  }

  Widget _buildKpiCard({
    required String title,
    required IconData icon,
    required String value,
    String? unit,
    Widget? badge,
    Color? badgeColor,
    String? subtext,
    Widget? subtextRow,
  }) {
    return Container(
      padding: const EdgeInsets.all(12),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(16),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withValues(alpha: 0.03),
            blurRadius: 8,
            offset: const Offset(0, 2),
          ),
        ],
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Expanded(
                child: Text(
                  title,
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: const TextStyle(
                    fontSize: 12,
                    fontWeight: FontWeight.w500,
                    color: Color(0xFF3E4947),
                  ),
                ),
              ),
              Container(
                width: 28,
                height: 28,
                decoration: BoxDecoration(
                  color: const Color(0xFFEFF4FF),
                  borderRadius: BorderRadius.circular(8),
                ),
                child: Icon(icon, size: 16, color: const Color(0xFF005C55)),
              ),
            ],
          ),
          const SizedBox(height: 8),
          Row(
            crossAxisAlignment: CrossAxisAlignment.baseline,
            textBaseline: TextBaseline.alphabetic,
            children: [
              Flexible(
                child: Text(
                  value,
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: const TextStyle(
                    fontSize: 19,
                    fontWeight: FontWeight.bold,
                    color: Color(0xFF0B1C30),
                    letterSpacing: -0.5,
                  ),
                ),
              ),
              if (unit != null)
                Text(
                  unit,
                  style: const TextStyle(
                    fontSize: 11,
                    fontWeight: FontWeight.normal,
                    color: Color(0xFF64748B),
                  ),
                ),
            ],
          ),
          const SizedBox(height: 6),
          if (badge != null)
            Container(
              padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 3),
              decoration: BoxDecoration(
                color: badgeColor ?? const Color(0xFFEFF4FF),
                borderRadius: BorderRadius.circular(12),
              ),
              child: badge,
            )
          else if (subtextRow != null)
            subtextRow
          else if (subtext != null)
            Text(
              subtext,
              style: const TextStyle(fontSize: 11, color: Color(0xFF64748B)),
            ),
        ],
      ),
    );
  }

  // ==========================================
  // 3. Sales Trend Chart (الشكل المرفق اعلاه)
  // ==========================================

  Widget _buildSalesTrendCard() {
    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(16),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withValues(alpha: 0.03),
            blurRadius: 8,
            offset: const Offset(0, 2),
          ),
        ],
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: const [
                    Text(
                      'اتجاه المبيعات',
                      style: TextStyle(
                        fontSize: 16,
                        fontWeight: FontWeight.bold,
                        color: Color(0xFF0B1C30),
                      ),
                    ),
                    SizedBox(height: 2),
                    Text(
                      'ارتفاع إيجابي (+14.2%)',
                      style: TextStyle(
                        fontSize: 11,
                        fontWeight: FontWeight.bold,
                        color: Color(0xFF006C49),
                      ),
                    ),
                  ],
                ),
              ),
              const SizedBox(width: 8),
              Container(
                padding: const EdgeInsets.all(2),
                decoration: BoxDecoration(
                  color: const Color(0xFFE5EEFF),
                  borderRadius: BorderRadius.circular(8),
                ),
                child: Row(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    InkWell(
                      onTap: () {
                        setState(() => _trendPeriod = 'monthly');
                      },
                      child: Container(
                        padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
                        decoration: BoxDecoration(
                          color: _trendPeriod == 'monthly' ? Colors.white : Colors.transparent,
                          borderRadius: BorderRadius.circular(6),
                          boxShadow: _trendPeriod == 'monthly'
                              ? [BoxShadow(color: Colors.black.withValues(alpha: 0.05), blurRadius: 3)]
                              : null,
                        ),
                        child: Text(
                          'شهري',
                          style: TextStyle(
                            fontSize: 11,
                            fontWeight: FontWeight.bold,
                            color: _trendPeriod == 'monthly' ? const Color(0xFF005C55) : const Color(0xFF64748B),
                          ),
                        ),
                      ),
                    ),
                    InkWell(
                      onTap: () {
                        setState(() => _trendPeriod = 'weekly');
                      },
                      child: Container(
                        padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
                        decoration: BoxDecoration(
                          color: _trendPeriod == 'weekly' ? Colors.white : Colors.transparent,
                          borderRadius: BorderRadius.circular(6),
                          boxShadow: _trendPeriod == 'weekly'
                              ? [BoxShadow(color: Colors.black.withValues(alpha: 0.05), blurRadius: 3)]
                              : null,
                        ),
                        child: Text(
                          'أسبوعي',
                          style: TextStyle(
                            fontSize: 11,
                            fontWeight: FontWeight.bold,
                            color: _trendPeriod == 'weekly' ? const Color(0xFF005C55) : const Color(0xFF64748B),
                          ),
                        ),
                      ),
                    ),
                  ],
                ),
              ),
            ],
          ),
          const SizedBox(height: 12),
          // Peak Banner Pill
          Container(
            padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
            decoration: BoxDecoration(
              color: const Color(0xFFEFF4FF),
              borderRadius: BorderRadius.circular(12),
            ),
            child: Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                Expanded(
                  child: Row(
                    children: [
                      Container(
                        width: 8,
                        height: 8,
                        decoration: const BoxDecoration(
                          color: Color(0xFF005C55),
                          shape: BoxShape.circle,
                        ),
                      ),
                      const SizedBox(width: 6),
                      Expanded(
                        child: Text(
                          _trendPeriod == 'monthly' ? 'أعلى ذروة بيع (يونيو):' : 'أعلى ذروة بيع (الأسبوع 4):',
                          overflow: TextOverflow.ellipsis,
                          style: const TextStyle(
                            fontSize: 12,
                            fontWeight: FontWeight.w500,
                            color: Color(0xFF0B1C30),
                          ),
                        ),
                      ),
                    ],
                  ),
                ),
                const SizedBox(width: 8),
                Text(
                  _data.salesPeakFormatted,
                  style: const TextStyle(
                    fontSize: 13,
                    fontWeight: FontWeight.bold,
                    color: Color(0xFF005C55),
                  ),
                ),
              ],
            ),
          ),
          const SizedBox(height: 12),
          // Responsive Curve
          SizedBox(
            height: 140,
            width: double.infinity,
            child: CustomPaint(
              painter: _SalesTrendPainter(isMonthly: _trendPeriod == 'monthly'),
            ),
          ),
          const SizedBox(height: 6),
          // Month Labels in RTL order with even distribution
          Row(
            children: const [
              Expanded(child: Center(child: Text('يونيو', style: TextStyle(fontSize: 10, fontWeight: FontWeight.bold, color: Color(0xFF005C55))))),
              Expanded(child: Center(child: Text('مايو', style: TextStyle(fontSize: 10, color: Color(0xFF64748B))))),
              Expanded(child: Center(child: Text('أبريل', style: TextStyle(fontSize: 10, color: Color(0xFF64748B))))),
              Expanded(child: Center(child: Text('مارس', style: TextStyle(fontSize: 10, color: Color(0xFF64748B))))),
              Expanded(child: Center(child: Text('فبراير', style: TextStyle(fontSize: 10, color: Color(0xFF64748B))))),
              Expanded(child: Center(child: Text('يناير', style: TextStyle(fontSize: 10, color: Color(0xFF64748B))))),
            ],
          ),
        ],
      ),
    );
  }

  // ==========================================
  // Section Header: 18 Dashboard Models
  // ==========================================

  Widget _buildGallerySectionHeader() {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Row(
          mainAxisAlignment: MainAxisAlignment.spaceBetween,
          children: [
            Expanded(
              child: Row(
                children: const [
                  Icon(Icons.dashboard_customize_outlined, size: 20, color: Color(0xFF005C55)),
                  SizedBox(width: 8),
                  Expanded(
                    child: Text(
                      'معرض الرسوم البيانية (18 نموذجاً)',
                      overflow: TextOverflow.ellipsis,
                      style: TextStyle(
                        fontSize: 16,
                        fontWeight: FontWeight.bold,
                        color: Color(0xFF0B1C30),
                      ),
                    ),
                  ),
                ],
              ),
            ),
            const SizedBox(width: 8),
            Container(
              padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 3),
              decoration: BoxDecoration(
                color: const Color(0xFF0F766E).withValues(alpha: 0.1),
                borderRadius: BorderRadius.circular(12),
              ),
              child: Text(
                widget.result != null ? 'بيانات حقيقية' : 'بيانات توضيحية',
                style: const TextStyle(
                  fontSize: 10,
                  fontWeight: FontWeight.bold,
                  color: Color(0xFF0F766E),
                ),
              ),
            ),
          ],
        ),
        const SizedBox(height: 4),
        Text(
          widget.result != null
              ? 'استكشف 18 نموذجاً بصرياً لتحليلات ${_data.fileName}'
              : 'استكشف كافة الرسوم البيانية التفاعلية لتحليلات بيانات الملف',
          maxLines: 1,
          overflow: TextOverflow.ellipsis,
          style: const TextStyle(
            fontSize: 12,
            color: Color(0xFF64748B),
          ),
        ),
      ],
    );
  }

  // ==========================================
  // Filter Chips
  // ==========================================

  Widget _buildFilterChips() {
    return SingleChildScrollView(
      scrollDirection: Axis.horizontal,
      padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 4),
      physics: const BouncingScrollPhysics(),
      child: Row(
        children: _categories.map((cat) {
          final isSelected = _selectedCategory == cat.id;
          return Padding(
            padding: const EdgeInsets.only(left: 8),
            child: InkWell(
              onTap: () {
                setState(() => _selectedCategory = cat.id);
              },
              borderRadius: BorderRadius.circular(20),
              child: AnimatedContainer(
                duration: const Duration(milliseconds: 200),
                padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 7),
                decoration: BoxDecoration(
                  color: isSelected ? const Color(0xFF0F766E) : const Color(0xFFEFF4FF),
                  borderRadius: BorderRadius.circular(20),
                  boxShadow: isSelected
                      ? [
                          BoxShadow(
                            color: const Color(0xFF0F766E).withValues(alpha: 0.25),
                            blurRadius: 6,
                            offset: const Offset(0, 2),
                          ),
                        ]
                      : null,
                ),
                child: Text(
                  cat.label,
                  style: TextStyle(
                    fontSize: 12,
                    fontWeight: isSelected ? FontWeight.bold : FontWeight.w500,
                    color: isSelected ? Colors.white : const Color(0xFF3E4947),
                  ),
                ),
              ),
            ),
          );
        }).toList(),
      ),
    );
  }

  // ==========================================
  // 18 Visual Cards Filter Logic
  // ==========================================

  List<Widget> _buildFilteredCards() {
    final List<Widget> cards = [];

    void addCard(String category, Widget card) {
      if (_selectedCategory == 'all' || _selectedCategory == category) {
        cards.add(Padding(
          padding: const EdgeInsets.only(bottom: 16),
          child: card,
        ));
      }
    }

    // 01. Line Chart (time)
    addCard('time', _buildCard01LineChart());

    // 02. Area Chart (time)
    addCard('time', _buildCard02AreaChart());

    // 03. Combined Chart (compare)
    addCard('compare', _buildCard03CombinedChart());

    // 04. Vertical Bar Chart (compare)
    addCard('compare', _buildCard04VerticalBarChart());

    // 05. Horizontal Bar Chart (compare)
    addCard('compare', _buildCard05HorizontalBarChart());

    // 06. Grouped Bar Chart (compare)
    addCard('compare', _buildCard06GroupedBarChart());

    // 07. Stacked Bar Chart (share)
    addCard('share', _buildCard07StackedBarChart());

    // 08. 100% Stacked Bar Chart (share)
    addCard('share', _buildCard08Stacked100BarChart());

    // 09. Donut Chart (share)
    addCard('share', _buildCard09DonutChart());

    // 10. Pie Chart (share)
    addCard('share', _buildCard10PieChart());

    // 11. Treemap (share)
    addCard('share', _buildCard11Treemap());

    // 12. Waterfall Chart (advanced)
    addCard('advanced', _buildCard12WaterfallChart());

    // 13. Scatter Plot (rel)
    addCard('rel', _buildCard13ScatterPlot());

    // 14. Histogram (advanced)
    addCard('advanced', _buildCard14Histogram());

    // 15. Box Plot (advanced)
    addCard('advanced', _buildCard15BoxPlot());

    // 16. Heatmap (advanced)
    addCard('advanced', _buildCard16Heatmap());

    // 17. Pareto Chart (advanced)
    addCard('advanced', _buildCard17ParetoChart());

    // 18. Bullet Chart (compare)
    addCard('compare', _buildCard18BulletChart());

    return cards;
  }

  // ==========================================
  // Base Card Wrapper
  // ==========================================

  Widget _buildCardBase({
    required String numberLabel,
    required String title,
    Widget? trailing,
    required Widget content,
  }) {
    return Container(
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(16),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withValues(alpha: 0.04),
            blurRadius: 10,
            offset: const Offset(0, 3),
          ),
        ],
        border: Border.all(color: const Color(0xFFEFF4FF), width: 1),
      ),
      padding: const EdgeInsets.all(16),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          // Header Row
          Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Row(
                      children: [
                        Container(
                          width: 4,
                          height: 14,
                          decoration: BoxDecoration(
                            color: const Color(0xFF0F766E),
                            borderRadius: BorderRadius.circular(2),
                          ),
                        ),
                        const SizedBox(width: 6),
                        Flexible(
                          child: Text(
                            numberLabel,
                            overflow: TextOverflow.ellipsis,
                            style: const TextStyle(
                              fontSize: 11,
                              color: Color(0xFF64748B),
                              fontWeight: FontWeight.w500,
                            ),
                          ),
                        ),
                      ],
                    ),
                    const SizedBox(height: 4),
                    Text(
                      title,
                      style: const TextStyle(
                        fontSize: 15,
                        fontWeight: FontWeight.bold,
                        color: Color(0xFF0B1C30),
                      ),
                    ),
                  ],
                ),
              ),
              ?trailing,
            ],
          ),
          const SizedBox(height: 12),
          content,
        ],
      ),
    );
  }

  // =========================================================================
  // CARD 01: Line Chart (اتجاه المبيعات الحقيقي)
  // =========================================================================

  Widget _buildCard01LineChart() {
    return _buildCardBase(
      numberLabel: '01 • رسم بياني خطي',
      title: 'اتجاه ${_data.primaryMetricName}',
      trailing: Container(
        padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 3),
        decoration: BoxDecoration(
          color: (_data.isTrendPositive ? const Color(0xFF006C49) : const Color(0xFFBA1A1A)).withValues(alpha: 0.1),
          borderRadius: BorderRadius.circular(12),
        ),
        child: Row(
          mainAxisSize: MainAxisSize.min,
          children: [
            Icon(
              _data.isTrendPositive ? Icons.trending_up : Icons.trending_down,
              size: 14,
              color: _data.isTrendPositive ? const Color(0xFF006C49) : const Color(0xFFBA1A1A),
            ),
            const SizedBox(width: 3),
            Text(
              _data.trendPercentage,
              style: TextStyle(
                fontSize: 11,
                fontWeight: FontWeight.bold,
                color: _data.isTrendPositive ? const Color(0xFF006C49) : const Color(0xFFBA1A1A),
              ),
            ),
          ],
        ),
      ),
      content: Container(
        height: 180,
        padding: const EdgeInsets.all(12),
        decoration: BoxDecoration(
          color: const Color(0xFFEFF4FF).withValues(alpha: 0.5),
          borderRadius: BorderRadius.circular(12),
        ),
        child: Column(
          children: [
            Expanded(
              child: CustomPaint(
                size: Size.infinite,
                painter: _LineChartPainter(
                  normPoints: _data.linePoints,
                  peakIdx: _data.peakIndex,
                  peakTooltip: _data.peakTooltipText,
                ),
              ),
            ),
            const SizedBox(height: 8),
            Directionality(
              textDirection: TextDirection.rtl,
              child: Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: List.generate(_data.lineXLabels.length, (idx) {
                  final isPeak = idx == _data.peakIndex;
                  return Expanded(
                    child: Text(
                      _data.lineXLabels[idx],
                      textAlign: TextAlign.center,
                      maxLines: 1,
                      style: TextStyle(
                        fontSize: 10,
                        color: isPeak ? const Color(0xFF0F766E) : const Color(0xFF64748B),
                        fontWeight: isPeak ? FontWeight.bold : FontWeight.normal,
                      ),
                    ),
                  );
                }),
              ),
            ),
          ],
        ),
      ),
    );
  }

  // =========================================================================
  // CARD 02: Area Chart (حجم المبيعات عبر الزمن)
  // =========================================================================

  Widget _buildCard02AreaChart() {
    return _buildCardBase(
      numberLabel: '02 • رسم مساحي',
      title: 'حجم ${_data.primaryMetricName} عبر الزمن',
      trailing: Text(
        _data.areaTotalFormatted,
        style: const TextStyle(
          fontSize: 12,
          fontWeight: FontWeight.bold,
          color: Color(0xFF0F766E),
        ),
      ),
      content: Container(
        height: 175,
        padding: const EdgeInsets.all(12),
        decoration: BoxDecoration(
          color: const Color(0xFFEFF4FF).withValues(alpha: 0.5),
          borderRadius: BorderRadius.circular(12),
        ),
        child: Column(
          children: [
            Expanded(
              child: CustomPaint(
                size: Size.infinite,
                painter: _AreaChartPainter(normPoints: _data.areaPoints),
              ),
            ),
            const SizedBox(height: 6),
            Directionality(
              textDirection: TextDirection.rtl,
              child: Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: _data.areaXLabels.map((month) {
                  return Expanded(
                    child: Text(
                      month,
                      textAlign: TextAlign.center,
                      maxLines: 1,
                      style: const TextStyle(fontSize: 10, color: Color(0xFF64748B)),
                    ),
                  );
                }).toList(),
              ),
            ),
          ],
        ),
      ),
    );
  }

  // =========================================================================
  // CARD 03: Combined Chart (المبيعات وهامش الربح)
  // =========================================================================

  Widget _buildCard03CombinedChart() {
    return _buildCardBase(
      numberLabel: '03 • رسم مدمج',
      title: '${_data.primaryMetricName} وهامش الربح',
      trailing: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          Row(
            mainAxisSize: MainAxisSize.min,
            children: [
              Container(width: 8, height: 8, color: const Color(0xFF0F766E)),
              const SizedBox(width: 4),
              Text(_data.primaryMetricName, style: const TextStyle(fontSize: 10, color: Color(0xFF64748B))),
            ],
          ),
          const SizedBox(width: 10),
          Row(
            mainAxisSize: MainAxisSize.min,
            children: [
              Container(width: 10, height: 3, color: const Color(0xFF006C49)),
              const SizedBox(width: 4),
              const Text('الهامش %', style: TextStyle(fontSize: 10, color: Color(0xFF64748B))),
            ],
          ),
        ],
      ),
      content: Container(
        height: 180,
        padding: const EdgeInsets.all(12),
        decoration: BoxDecoration(
          color: const Color(0xFFEFF4FF).withValues(alpha: 0.5),
          borderRadius: BorderRadius.circular(12),
        ),
        child: Column(
          children: [
            Expanded(
              child: CustomPaint(
                size: Size.infinite,
                painter: _CombinedChartPainter(
                  barHeights: _data.comboBarHeights,
                  margins: _data.comboMargins,
                  badge: _data.comboMarginBadge,
                ),
              ),
            ),
            const SizedBox(height: 6),
            Directionality(
              textDirection: TextDirection.rtl,
              child: Row(
                mainAxisAlignment: MainAxisAlignment.spaceAround,
                children: _data.comboLabels.map((lbl) {
                  return Expanded(
                    child: Text(
                      lbl,
                      textAlign: TextAlign.center,
                      maxLines: 1,
                      style: const TextStyle(fontSize: 10, color: Color(0xFF64748B)),
                    ),
                  );
                }).toList(),
              ),
            ),
          ],
        ),
      ),
    );
  }

  // =========================================================================
  // CARD 04: Vertical Bar Chart (مقارنة المبيعات حسب الفئة)
  // =========================================================================

  Widget _buildCard04VerticalBarChart() {
    return _buildCardBase(
      numberLabel: '04 • أعمدة رأسية',
      title: 'مقارنة ${_data.primaryMetricName} حسب الفئة',
      trailing: Text(
        _data.categoriesSubtitle,
        style: const TextStyle(fontSize: 11, color: Color(0xFF64748B)),
      ),
      content: Container(
        height: 175,
        padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
        decoration: BoxDecoration(
          color: const Color(0xFFEFF4FF).withValues(alpha: 0.5),
          borderRadius: BorderRadius.circular(12),
        ),
        child: Directionality(
          textDirection: TextDirection.rtl,
          child: Row(
            crossAxisAlignment: CrossAxisAlignment.end,
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: _data.topCategories.map((cat) {
              return _buildVerticalBarItem(
                label: cat.label,
                value: cat.value,
                factor: cat.factor,
                color: cat.color,
              );
            }).toList(),
          ),
        ),
      ),
    );
  }

  Widget _buildVerticalBarItem({
    required String label,
    required String value,
    required double factor,
    required Color color,
  }) {
    return Expanded(
      child: Padding(
        padding: const EdgeInsets.symmetric(horizontal: 4),
        child: Column(
          mainAxisAlignment: MainAxisAlignment.end,
          children: [
            Text(
              value,
              style: const TextStyle(fontSize: 10, fontWeight: FontWeight.bold, color: Color(0xFF0B1C30)),
            ),
            const SizedBox(height: 6),
            Expanded(
              child: Align(
                alignment: Alignment.bottomCenter,
                child: FractionallySizedBox(
                  heightFactor: factor,
                  widthFactor: 0.75,
                  child: Container(
                    decoration: BoxDecoration(
                      color: color,
                      borderRadius: const BorderRadius.vertical(top: Radius.circular(6)),
                    ),
                  ),
                ),
              ),
            ),
            const SizedBox(height: 6),
            Text(
              label,
              maxLines: 1,
              overflow: TextOverflow.ellipsis,
              style: const TextStyle(fontSize: 10, color: Color(0xFF64748B)),
            ),
          ],
        ),
      ),
    );
  }

  // =========================================================================
  // CARD 05: Horizontal Bar Chart (أفضل المنتجات مبيعًا)
  // =========================================================================

  Widget _buildCard05HorizontalBarChart() {
    return _buildCardBase(
      numberLabel: '05 • أشرطة أفقية',
      title: 'أفضل العناصر في ${_data.primaryMetricName}',
      trailing: const Icon(Icons.leaderboard, size: 20, color: Color(0xFF0F766E)),
      content: Container(
        padding: const EdgeInsets.all(12),
        decoration: BoxDecoration(
          color: const Color(0xFFEFF4FF).withValues(alpha: 0.5),
          borderRadius: BorderRadius.circular(12),
        ),
        child: Column(
          children: _data.bestSellers.map((item) {
            return Padding(
              padding: const EdgeInsets.only(bottom: 10),
              child: _buildHorizontalBarRow(item.name, item.amount, item.ratio, item.color),
            );
          }).toList(),
        ),
      ),
    );
  }

  Widget _buildHorizontalBarRow(String title, String amount, double ratio, Color color) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        Row(
          mainAxisAlignment: MainAxisAlignment.spaceBetween,
          children: [
            Expanded(
              child: Text(
                title,
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
                style: const TextStyle(fontSize: 11, fontWeight: FontWeight.w600, color: Color(0xFF0B1C30)),
              ),
            ),
            const SizedBox(width: 8),
            Text(amount, style: const TextStyle(fontSize: 11, fontWeight: FontWeight.bold, color: Color(0xFF0F766E))),
          ],
        ),
        const SizedBox(height: 5),
        Container(
          height: 8,
          decoration: BoxDecoration(
            color: const Color(0xFFE2E8F0),
            borderRadius: BorderRadius.circular(4),
          ),
          child: Align(
            alignment: Alignment.centerRight,
            child: FractionallySizedBox(
              widthFactor: ratio,
              child: Container(
                decoration: BoxDecoration(
                  color: color,
                  borderRadius: BorderRadius.circular(4),
                ),
              ),
            ),
          ),
        ),
      ],
    );
  }

  // =========================================================================
  // CARD 06: Grouped Bar Chart (مقارنة المبيعات بين الفترات / الفروع)
  // =========================================================================

  Widget _buildCard06GroupedBarChart() {
    return _buildCardBase(
      numberLabel: '06 • أعمدة مجمعة',
      title: 'مقارنة ${_data.primaryMetricName} بين الفترات',
      trailing: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          Row(
            children: [
              Container(width: 8, height: 8, color: const Color(0xFF0F766E)),
              const SizedBox(width: 4),
              Text(_data.groupedLegendLabel1, style: const TextStyle(fontSize: 10, color: Color(0xFF64748B))),
            ],
          ),
          const SizedBox(width: 10),
          Row(
            children: [
              Container(width: 8, height: 8, color: const Color(0xFF94A3B8)),
              const SizedBox(width: 4),
              Text(_data.groupedLegendLabel2, style: const TextStyle(fontSize: 10, color: Color(0xFF64748B))),
            ],
          ),
        ],
      ),
      content: Container(
        height: 175,
        padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
        decoration: BoxDecoration(
          color: const Color(0xFFEFF4FF).withValues(alpha: 0.5),
          borderRadius: BorderRadius.circular(12),
        ),
        child: Directionality(
          textDirection: TextDirection.rtl,
          child: Row(
            crossAxisAlignment: CrossAxisAlignment.end,
            mainAxisAlignment: MainAxisAlignment.spaceAround,
            children: _data.groupedBranches.map((b) => _buildGroupedColumn(b.label, b.val1, b.val2)).toList(),
          ),
        ),
      ),
    );
  }

  Widget _buildGroupedColumn(String label, double val1, double val2) {
    return Column(
      mainAxisAlignment: MainAxisAlignment.end,
      children: [
        Expanded(
          child: Row(
            crossAxisAlignment: CrossAxisAlignment.end,
            children: [
              FractionallySizedBox(
                heightFactor: val1,
                child: Container(
                  width: 18,
                  decoration: const BoxDecoration(
                    color: Color(0xFF0F766E),
                    borderRadius: BorderRadius.vertical(top: Radius.circular(3)),
                  ),
                ),
              ),
              const SizedBox(width: 4),
              FractionallySizedBox(
                heightFactor: val2,
                child: Container(
                  width: 18,
                  decoration: const BoxDecoration(
                    color: Color(0xFF94A3B8),
                    borderRadius: BorderRadius.vertical(top: Radius.circular(3)),
                  ),
                ),
              ),
            ],
          ),
        ),
        const SizedBox(height: 8),
        Text(label, style: const TextStyle(fontSize: 11, color: Color(0xFF64748B))),
      ],
    );
  }

  // =========================================================================
  // CARD 07: Stacked Bar Chart (مكونات المبيعات حسب الفترة)
  // =========================================================================

  Widget _buildCard07StackedBarChart() {
    return _buildCardBase(
      numberLabel: '07 • أعمدة مكدسة',
      title: 'مكونات ${_data.primaryMetricName} حسب الفترة',
      trailing: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          Row(
            children: [
              Container(width: 6, height: 6, decoration: const BoxDecoration(color: Color(0xFF0F766E), shape: BoxShape.circle)),
              const SizedBox(width: 3),
              const Text('أونلاين', style: TextStyle(fontSize: 10, color: Color(0xFF64748B))),
            ],
          ),
          const SizedBox(width: 8),
          Row(
            children: [
              Container(width: 6, height: 6, decoration: const BoxDecoration(color: Color(0xFF006C49), shape: BoxShape.circle)),
              const SizedBox(width: 3),
              const Text('فروع', style: TextStyle(fontSize: 10, color: Color(0xFF64748B))),
            ],
          ),
          const SizedBox(width: 8),
          Row(
            children: [
              Container(width: 6, height: 6, decoration: const BoxDecoration(color: Color(0xFF616980), shape: BoxShape.circle)),
              const SizedBox(width: 3),
              const Text('جملة', style: TextStyle(fontSize: 10, color: Color(0xFF64748B))),
            ],
          ),
        ],
      ),
      content: Container(
        height: 175,
        padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
        decoration: BoxDecoration(
          color: const Color(0xFFEFF4FF).withValues(alpha: 0.5),
          borderRadius: BorderRadius.circular(12),
        ),
        child: Directionality(
          textDirection: TextDirection.rtl,
          child: Row(
            crossAxisAlignment: CrossAxisAlignment.end,
            mainAxisAlignment: MainAxisAlignment.spaceAround,
            children: _data.stackedPeriods.map((p) {
              return _buildStackedColumn(p.label, p.r1, p.r2, p.r3, totalHeightFactor: p.totalHeightFactor, isBold: p.isBold);
            }).toList(),
          ),
        ),
      ),
    );
  }

  Widget _buildStackedColumn(
    String label,
    double r1,
    double r2,
    double r3, {
    required double totalHeightFactor,
    bool isBold = false,
  }) {
    return Column(
      mainAxisAlignment: MainAxisAlignment.end,
      children: [
        Expanded(
          child: FractionallySizedBox(
            heightFactor: totalHeightFactor,
            child: ClipRRect(
              borderRadius: const BorderRadius.vertical(top: Radius.circular(4)),
              child: SizedBox(
                width: 32,
                child: Column(
                  children: [
                    Expanded(flex: (r3 * 100).toInt().clamp(1, 100), child: Container(color: const Color(0xFF616980))),
                    Expanded(flex: (r2 * 100).toInt().clamp(1, 100), child: Container(color: const Color(0xFF006C49))),
                    Expanded(flex: (r1 * 100).toInt().clamp(1, 100), child: Container(color: const Color(0xFF0F766E))),
                  ],
                ),
              ),
            ),
          ),
        ),
        const SizedBox(height: 8),
        Text(
          label,
          style: TextStyle(
            fontSize: 11,
            color: isBold ? const Color(0xFF0B1C30) : const Color(0xFF64748B),
            fontWeight: isBold ? FontWeight.bold : FontWeight.normal,
          ),
        ),
      ],
    );
  }

  // =========================================================================
  // CARD 08: 100% Stacked Bar Chart (النسب المئوية لمكونات المبيعات)
  // =========================================================================

  Widget _buildCard08Stacked100BarChart() {
    return _buildCardBase(
      numberLabel: '08 • أعمدة مكدسة 100%',
      title: 'النسب المئوية لمكونات ${_data.primaryMetricName}',
      trailing: const Text(
        'معدل النمو 100%',
        style: TextStyle(fontSize: 11, fontWeight: FontWeight.bold, color: Color(0xFF006C49)),
      ),
      content: Container(
        padding: const EdgeInsets.all(14),
        decoration: BoxDecoration(
          color: const Color(0xFFEFF4FF).withValues(alpha: 0.5),
          borderRadius: BorderRadius.circular(12),
        ),
        child: Column(
          children: _data.stacked100Rows.map((r) {
            return Padding(
              padding: const EdgeInsets.only(bottom: 12),
              child: _build100BarRow(r.period, r.caption, r.w1, r.w2, r.w3, isHighlight: r.isHighlight),
            );
          }).toList(),
        ),
      ),
    );
  }

  Widget _build100BarRow(String year, String caption, int w1, int w2, int w3, {bool isHighlight = false}) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        Row(
          mainAxisAlignment: MainAxisAlignment.spaceBetween,
          children: [
            Text(
              year,
              style: TextStyle(
                fontSize: 11,
                fontWeight: isHighlight ? FontWeight.bold : FontWeight.w500,
                color: isHighlight ? const Color(0xFF0B1C30) : const Color(0xFF64748B),
              ),
            ),
            const SizedBox(width: 8),
            Expanded(
              child: Text(
                caption,
                textAlign: TextAlign.end,
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
                style: TextStyle(
                  fontSize: 10,
                  color: isHighlight ? const Color(0xFF0F766E) : const Color(0xFF64748B),
                  fontWeight: isHighlight ? FontWeight.w600 : FontWeight.normal,
                ),
              ),
            ),
          ],
        ),
        const SizedBox(height: 5),
        ClipRRect(
          borderRadius: BorderRadius.circular(10),
          child: SizedBox(
            height: 14,
            child: Row(
              children: [
                Expanded(flex: w1, child: Container(color: const Color(0xFF0F766E))),
                Expanded(flex: w2, child: Container(color: const Color(0xFF006C49))),
                Expanded(flex: w3, child: Container(color: const Color(0xFF616980))),
              ],
            ),
          ),
        ),
      ],
    );
  }

  // =========================================================================
  // CARD 09: Donut Chart (توزيع المبيعات)
  // =========================================================================

  Widget _buildCard09DonutChart() {
    return _buildCardBase(
      numberLabel: '09 • رسم دائري مفرغ',
      title: 'توزيع ${_data.primaryMetricName}',
      content: Container(
        padding: const EdgeInsets.all(14),
        decoration: BoxDecoration(
          color: const Color(0xFFEFF4FF).withValues(alpha: 0.5),
          borderRadius: BorderRadius.circular(12),
        ),
        child: Row(
          children: [
            // Donut Canvas
            SizedBox(
              width: 120,
              height: 120,
              child: Stack(
                alignment: Alignment.center,
                children: [
                  CustomPaint(
                    size: const Size(120, 120),
                    painter: _DonutChartPainter(segments: _data.donutSegments),
                  ),
                  Column(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      const Text('الإجمالي', style: TextStyle(fontSize: 10, color: Color(0xFF64748B))),
                      Text(
                        _data.donutTotalFormatted,
                        style: const TextStyle(fontSize: 13, fontWeight: FontWeight.bold, color: Color(0xFF0B1C30)),
                      ),
                      const Text('ر.س', style: TextStyle(fontSize: 9, color: Color(0xFF64748B))),
                    ],
                  ),
                ],
              ),
            ),
            const SizedBox(width: 16),
            // Legend
            Expanded(
              child: Column(
                children: _data.donutSegments.map((s) {
                  return Padding(
                    padding: const EdgeInsets.only(bottom: 8),
                    child: _buildDonutLegendItem(s.label, s.amount, s.color),
                  );
                }).toList(),
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildDonutLegendItem(String title, String amount, Color color) {
    return Row(
      mainAxisAlignment: MainAxisAlignment.spaceBetween,
      children: [
        Expanded(
          child: Row(
            children: [
              Container(width: 9, height: 9, decoration: BoxDecoration(color: color, shape: BoxShape.circle)),
              const SizedBox(width: 6),
              Expanded(
                child: Text(
                  title,
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: const TextStyle(fontSize: 11, color: Color(0xFF0B1C30)),
                ),
              ),
            ],
          ),
        ),
        const SizedBox(width: 4),
        Text(amount, style: const TextStyle(fontSize: 11, fontWeight: FontWeight.bold, color: Color(0xFF0B1C30))),
      ],
    );
  }

  // =========================================================================
  // CARD 10: Pie Chart (نسب المبيعات حسب الفئة)
  // =========================================================================

  Widget _buildCard10PieChart() {
    return _buildCardBase(
      numberLabel: '10 • رسم دائري كامل',
      title: 'نسب ${_data.primaryMetricName} حسب الفئة',
      trailing: Text(
        _data.pieSubtitle,
        style: const TextStyle(fontSize: 11, color: Color(0xFF64748B)),
      ),
      content: Container(
        padding: const EdgeInsets.all(14),
        decoration: BoxDecoration(
          color: const Color(0xFFEFF4FF).withValues(alpha: 0.5),
          borderRadius: BorderRadius.circular(12),
        ),
        child: Row(
          children: [
            SizedBox(
              width: 110,
              height: 110,
              child: CustomPaint(
                size: const Size(110, 110),
                painter: _PieChartPainter(segments: _data.pieSegments),
              ),
            ),
            const SizedBox(width: 16),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: _data.pieSegments.map((s) {
                  return Padding(
                    padding: const EdgeInsets.only(bottom: 8),
                    child: _buildPieLegendItem(s.label, s.color),
                  );
                }).toList(),
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildPieLegendItem(String title, Color color) {
    return Row(
      children: [
        Container(width: 10, height: 10, decoration: BoxDecoration(color: color, borderRadius: BorderRadius.circular(2))),
        const SizedBox(width: 6),
        Expanded(
          child: Text(
            title,
            maxLines: 1,
            overflow: TextOverflow.ellipsis,
            style: const TextStyle(fontSize: 11, fontWeight: FontWeight.w600, color: Color(0xFF0B1C30)),
          ),
        ),
      ],
    );
  }

  // =========================================================================
  // CARD 11: Treemap (خريطة شجرية)
  // =========================================================================

  Widget _buildCard11Treemap() {
    final t = _data.treemap;
    return _buildCardBase(
      numberLabel: '11 • خريطة شجرية (Treemap)',
      title: 'مساهمة الفئات في إجمالي ${_data.primaryMetricName}',
      content: Container(
        height: 185,
        padding: const EdgeInsets.all(8),
        decoration: BoxDecoration(
          color: const Color(0xFFEFF4FF).withValues(alpha: 0.5),
          borderRadius: BorderRadius.circular(12),
        ),
        child: Row(
          children: [
            // Big Block (60%)
            Expanded(
              flex: 7,
              child: Container(
                margin: const EdgeInsets.all(3),
                padding: const EdgeInsets.all(10),
                decoration: BoxDecoration(
                  color: const Color(0xFF0F766E),
                  borderRadius: BorderRadius.circular(8),
                ),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    Row(
                      children: [
                        const Icon(Icons.laptop_mac, color: Colors.white, size: 16),
                        const SizedBox(width: 4),
                        Expanded(
                          child: Text(
                            t.block1Title,
                            overflow: TextOverflow.ellipsis,
                            style: const TextStyle(color: Colors.white, fontSize: 11, fontWeight: FontWeight.bold),
                          ),
                        ),
                      ],
                    ),
                    Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(t.block1Amount, style: const TextStyle(color: Colors.white, fontSize: 18, fontWeight: FontWeight.bold)),
                        Text(t.block1Subtitle, style: const TextStyle(color: Colors.white70, fontSize: 9)),
                      ],
                    ),
                  ],
                ),
              ),
            ),
            // Right Partition (40%)
            Expanded(
              flex: 5,
              child: Column(
                children: [
                  Expanded(
                    flex: 1,
                    child: Container(
                      margin: const EdgeInsets.all(3),
                      padding: const EdgeInsets.symmetric(horizontal: 6, vertical: 4),
                      decoration: BoxDecoration(
                        color: const Color(0xFF005C55),
                        borderRadius: BorderRadius.circular(8),
                      ),
                      child: Row(
                        mainAxisAlignment: MainAxisAlignment.spaceBetween,
                        children: [
                          Expanded(
                            child: Text(
                              t.block2Title,
                              overflow: TextOverflow.ellipsis,
                              style: const TextStyle(color: Colors.white, fontSize: 10, fontWeight: FontWeight.bold),
                            ),
                          ),
                          const SizedBox(width: 4),
                          Text(t.block2Amount, style: const TextStyle(color: Colors.white, fontSize: 12, fontWeight: FontWeight.bold)),
                        ],
                      ),
                    ),
                  ),
                  Expanded(
                    flex: 1,
                    child: Row(
                      children: [
                        Expanded(
                          child: Container(
                            margin: const EdgeInsets.all(3),
                            padding: const EdgeInsets.symmetric(horizontal: 4, vertical: 2),
                            decoration: BoxDecoration(
                              color: const Color(0xFF006C49),
                              borderRadius: BorderRadius.circular(8),
                            ),
                            child: Column(
                              mainAxisAlignment: MainAxisAlignment.center,
                              children: [
                                Text(t.block3Title, maxLines: 1, overflow: TextOverflow.ellipsis, style: const TextStyle(color: Colors.white, fontSize: 9)),
                                Text(t.block3Amount, style: const TextStyle(color: Colors.white, fontSize: 11, fontWeight: FontWeight.bold)),
                              ],
                            ),
                          ),
                        ),
                        Expanded(
                          child: Container(
                            margin: const EdgeInsets.all(3),
                            padding: const EdgeInsets.symmetric(horizontal: 4, vertical: 2),
                            decoration: BoxDecoration(
                              color: const Color(0xFF495167),
                              borderRadius: BorderRadius.circular(8),
                            ),
                            child: Column(
                              mainAxisAlignment: MainAxisAlignment.center,
                              children: [
                                Text(t.block4Title, maxLines: 1, overflow: TextOverflow.ellipsis, style: const TextStyle(color: Colors.white, fontSize: 9)),
                                Text(t.block4Amount, style: const TextStyle(color: Colors.white, fontSize: 11, fontWeight: FontWeight.bold)),
                              ],
                            ),
                          ),
                        ),
                      ],
                    ),
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }

  // =========================================================================
  // CARD 12: Waterfall Chart (مخطط الشلال)
  // =========================================================================

  Widget _buildCard12WaterfallChart() {
    return _buildCardBase(
      numberLabel: '12 • مخطط الشلال',
      title: 'من ${_data.primaryMetricName} إلى مجمل الربح',
      trailing: Container(
        padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 3),
        decoration: BoxDecoration(
          color: const Color(0xFF006C49).withValues(alpha: 0.1),
          borderRadius: BorderRadius.circular(12),
        ),
        child: Text(
          _data.waterfallNetFormatted,
          style: const TextStyle(fontSize: 11, fontWeight: FontWeight.bold, color: Color(0xFF006C49)),
        ),
      ),
      content: Container(
        height: 180,
        padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
        decoration: BoxDecoration(
          color: const Color(0xFFEFF4FF).withValues(alpha: 0.5),
          borderRadius: BorderRadius.circular(12),
        ),
        child: Directionality(
          textDirection: TextDirection.rtl,
          child: Row(
            crossAxisAlignment: CrossAxisAlignment.end,
            mainAxisAlignment: MainAxisAlignment.spaceAround,
            children: [
              _buildWaterfallColumn(_data.primaryMetricName, _data.revenueStr, _data.waterfallRevenueHeight, const Color(0xFF0F766E), bottomOffset: 0),
              _buildWaterfallColumn('التكلفة', _data.cogsStr, _data.waterfallCogsHeight, const Color(0xFFBA1A1A), bottomOffset: _data.waterfallCogsOffset),
              _buildWaterfallColumn('الخصومات', _data.discountsStr, _data.waterfallDiscountsHeight, const Color(0xFFBA1A1A), bottomOffset: _data.waterfallDiscountsOffset),
              _buildWaterfallColumn('مجمل الربح', _data.grossProfitStr, _data.waterfallProfitHeight, const Color(0xFF006C49), bottomOffset: 0, isBold: true),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildWaterfallColumn(String label, String value, double height, Color color, {double bottomOffset = 0, bool isBold = false}) {
    final isNegative = value.startsWith('-');
    return Expanded(
      child: Column(
        mainAxisAlignment: MainAxisAlignment.end,
        children: [
          Text(
            value,
            style: TextStyle(
              fontSize: 10,
              fontWeight: FontWeight.bold,
              color: isNegative ? const Color(0xFFBA1A1A) : color,
            ),
          ),
          const SizedBox(height: 4),
          Container(
            margin: EdgeInsets.only(bottom: bottomOffset),
            width: 28,
            height: height,
            decoration: BoxDecoration(
              color: color,
              borderRadius: BorderRadius.circular(4),
            ),
          ),
          const SizedBox(height: 6),
          Text(
            label,
            maxLines: 1,
            overflow: TextOverflow.ellipsis,
            style: TextStyle(
              fontSize: 10,
              color: isBold ? const Color(0xFF0B1C30) : const Color(0xFF64748B),
              fontWeight: isBold ? FontWeight.bold : FontWeight.normal,
            ),
          ),
        ],
      ),
    );
  }

  // =========================================================================
  // CARD 13: Scatter Plot (رسم التشتت)
  // =========================================================================

  Widget _buildCard13ScatterPlot() {
    return _buildCardBase(
      numberLabel: '13 • رسم التشتت',
      title: 'العلاقة بين المتغيرات في السجلات',
      trailing: Text(
        _data.scatterRelationLabel,
        style: const TextStyle(fontSize: 11, color: Color(0xFF64748B)),
      ),
      content: Container(
        height: 175,
        padding: const EdgeInsets.all(12),
        decoration: BoxDecoration(
          color: const Color(0xFFEFF4FF).withValues(alpha: 0.5),
          borderRadius: BorderRadius.circular(12),
        ),
        child: Column(
          children: [
            Expanded(
              child: CustomPaint(
                size: Size.infinite,
                painter: _ScatterPlotPainter(points: _data.scatterPoints),
              ),
            ),
            const SizedBox(height: 6),
            Directionality(
              textDirection: TextDirection.rtl,
              child: Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  Expanded(
                    child: Text(_data.scatterBottomLeft, maxLines: 1, overflow: TextOverflow.ellipsis, style: const TextStyle(fontSize: 9, color: Color(0xFF64748B))),
                  ),
                  const SizedBox(width: 8),
                  Expanded(
                    child: Text(_data.scatterBottomRight, textAlign: TextAlign.end, maxLines: 1, overflow: TextOverflow.ellipsis, style: const TextStyle(fontSize: 9, color: Color(0xFF64748B))),
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }

  // =========================================================================
  // CARD 14: Histogram (مدرج تكراري)
  // =========================================================================

  Widget _buildCard14Histogram() {
    return _buildCardBase(
      numberLabel: '14 • مدرج تكراري (Histogram)',
      title: 'توزيع قيم ${_data.primaryMetricName}',
      trailing: Text(
        _data.histogramCountLabel,
        style: const TextStyle(fontSize: 11, fontWeight: FontWeight.bold, color: Color(0xFF0F766E)),
      ),
      content: Container(
        height: 175,
        padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 12),
        decoration: BoxDecoration(
          color: const Color(0xFFEFF4FF).withValues(alpha: 0.5),
          borderRadius: BorderRadius.circular(12),
        ),
        child: Directionality(
          textDirection: TextDirection.rtl,
          child: Row(
            crossAxisAlignment: CrossAxisAlignment.end,
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: _data.histogramBins.map((bin) {
              return _buildHistogramBin(
                bin.label,
                bin.count,
                bin.height,
                const Color(0xFF0F766E),
                isPeak: bin.isPeak,
              );
            }).toList(),
          ),
        ),
      ),
    );
  }

  Widget _buildHistogramBin(String binLabel, String count, double height, Color color, {bool isPeak = false}) {
    return Expanded(
      child: Padding(
        padding: const EdgeInsets.symmetric(horizontal: 3),
        child: Column(
          mainAxisAlignment: MainAxisAlignment.end,
          children: [
            Text(
              count,
              style: TextStyle(
                fontSize: 9,
                fontWeight: FontWeight.bold,
                color: isPeak ? const Color(0xFF0F766E) : const Color(0xFF64748B),
              ),
            ),
            const SizedBox(height: 4),
            Container(
              height: height,
              decoration: BoxDecoration(
                color: isPeak ? color : color.withValues(alpha: 0.5),
                borderRadius: const BorderRadius.vertical(top: Radius.circular(3)),
              ),
            ),
            const SizedBox(height: 6),
            Text(
              binLabel,
              maxLines: 1,
              overflow: TextOverflow.ellipsis,
              style: TextStyle(
                fontSize: 8,
                fontWeight: isPeak ? FontWeight.bold : FontWeight.normal,
                color: isPeak ? const Color(0xFF0B1C30) : const Color(0xFF64748B),
              ),
            ),
          ],
        ),
      ),
    );
  }

  // =========================================================================
  // CARD 15: Box Plot (مخطط الصندوق والطرفين)
  // =========================================================================

  Widget _buildCard15BoxPlot() {
    return _buildCardBase(
      numberLabel: '15 • مخطط الصندوق والطرفين',
      title: 'توزيع القيم واكتشاف الحالات الشاذة',
      content: Container(
        padding: const EdgeInsets.all(14),
        decoration: BoxDecoration(
          color: const Color(0xFFEFF4FF).withValues(alpha: 0.5),
          borderRadius: BorderRadius.circular(12),
        ),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            Text(
              _data.boxPlot1.title,
              style: const TextStyle(fontSize: 11, fontWeight: FontWeight.bold, color: Color(0xFF0B1C30)),
            ),
            const SizedBox(height: 6),
            SizedBox(
              height: 36,
              child: CustomPaint(
                size: Size.infinite,
                painter: _BoxPlotPainter(
                  whiskerStart: _data.boxPlot1.whiskerStart,
                  whiskerEnd: _data.boxPlot1.whiskerEnd,
                  boxStart: _data.boxPlot1.boxStart,
                  boxWidth: _data.boxPlot1.boxWidth,
                  medianPos: _data.boxPlot1.medianPos,
                  outliers: _data.boxPlot1.outliers,
                  boxColor: _data.boxPlot1.color,
                ),
              ),
            ),
            const SizedBox(height: 14),
            Text(
              _data.boxPlot2.title,
              style: const TextStyle(fontSize: 11, fontWeight: FontWeight.bold, color: Color(0xFF0B1C30)),
            ),
            const SizedBox(height: 6),
            SizedBox(
              height: 36,
              child: CustomPaint(
                size: Size.infinite,
                painter: _BoxPlotPainter(
                  whiskerStart: _data.boxPlot2.whiskerStart,
                  whiskerEnd: _data.boxPlot2.whiskerEnd,
                  boxStart: _data.boxPlot2.boxStart,
                  boxWidth: _data.boxPlot2.boxWidth,
                  medianPos: _data.boxPlot2.medianPos,
                  outliers: _data.boxPlot2.outliers,
                  boxColor: _data.boxPlot2.color,
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }

  // =========================================================================
  // CARD 16: Heatmap (خريطة حرارية)
  // =========================================================================

  Widget _buildCard16Heatmap() {
    return _buildCardBase(
      numberLabel: '16 • خريطة حرارية',
      title: 'كثافة العمليات حسب اليوم والفترة',
      trailing: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          const Text('أقل', style: TextStyle(fontSize: 9, color: Color(0xFF64748B))),
          const SizedBox(width: 4),
          Container(width: 8, height: 8, decoration: BoxDecoration(color: const Color(0xFF0F766E).withValues(alpha: 0.2), borderRadius: BorderRadius.circular(2))),
          const SizedBox(width: 2),
          Container(width: 8, height: 8, decoration: BoxDecoration(color: const Color(0xFF0F766E).withValues(alpha: 0.6), borderRadius: BorderRadius.circular(2))),
          const SizedBox(width: 2),
          Container(width: 8, height: 8, decoration: BoxDecoration(color: const Color(0xFF0F766E), borderRadius: BorderRadius.circular(2))),
          const SizedBox(width: 4),
          const Text('أعلى', style: TextStyle(fontSize: 9, color: Color(0xFF64748B))),
        ],
      ),
      content: Container(
        padding: const EdgeInsets.all(12),
        decoration: BoxDecoration(
          color: const Color(0xFFEFF4FF).withValues(alpha: 0.5),
          borderRadius: BorderRadius.circular(12),
        ),
        child: Column(
          children: [
            Row(
              children: const [
                Expanded(child: Text('اليوم', textAlign: TextAlign.center, style: TextStyle(fontSize: 10, color: Color(0xFF64748B)))),
                Expanded(child: Text('صباحاً', textAlign: TextAlign.center, style: TextStyle(fontSize: 10, color: Color(0xFF64748B)))),
                Expanded(child: Text('ظهراً', textAlign: TextAlign.center, style: TextStyle(fontSize: 10, color: Color(0xFF64748B)))),
                Expanded(child: Text('مساءً', textAlign: TextAlign.center, style: TextStyle(fontSize: 10, color: Color(0xFF64748B)))),
                Expanded(child: Text('ليلاً', textAlign: TextAlign.center, style: TextStyle(fontSize: 10, color: Color(0xFF64748B)))),
              ],
            ),
            const SizedBox(height: 8),
            ..._data.heatmapDays.map((d) {
              return Padding(
                padding: const EdgeInsets.only(bottom: 6),
                child: _buildHeatmapRow(d.day, d.values, isPeakDay: d.isPeakDay),
              );
            }),
          ],
        ),
      ),
    );
  }

  Widget _buildHeatmapRow(String day, List<double> values, {bool isPeakDay = false}) {
    return Row(
      children: [
        Expanded(
          child: Text(
            day,
            textAlign: TextAlign.center,
            style: TextStyle(
              fontSize: 10,
              fontWeight: isPeakDay ? FontWeight.bold : FontWeight.w500,
              color: isPeakDay ? const Color(0xFF0B1C30) : const Color(0xFF64748B),
            ),
          ),
        ),
        ...values.map((v) {
          final isMax = v >= 1.0;
          return Expanded(
            child: Container(
              margin: const EdgeInsets.symmetric(horizontal: 2),
              height: 24,
              decoration: BoxDecoration(
                color: const Color(0xFF0F766E).withValues(alpha: v.clamp(0.1, 1.0)),
                borderRadius: BorderRadius.circular(4),
              ),
              alignment: Alignment.center,
              child: isMax
                  ? const Text(
                      'ذروة',
                      style: TextStyle(fontSize: 9, fontWeight: FontWeight.bold, color: Colors.white),
                    )
                  : null,
            ),
          );
        }),
      ],
    );
  }

  // =========================================================================
  // CARD 17: Pareto Chart (مخطط باريتو 80/20)
  // =========================================================================

  Widget _buildCard17ParetoChart() {
    return _buildCardBase(
      numberLabel: '17 • مخطط باريتو (80/20)',
      title: 'العناصر الأكثر مساهمة في ${_data.primaryMetricName}',
      trailing: Container(
        padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 3),
        decoration: BoxDecoration(
          color: const Color(0xFF6CF8BB).withValues(alpha: 0.3),
          borderRadius: BorderRadius.circular(12),
        ),
        child: const Text(
          'قاعدة 80%',
          style: TextStyle(fontSize: 11, fontWeight: FontWeight.bold, color: Color(0xFF006C49)),
        ),
      ),
      content: Container(
        height: 175,
        padding: const EdgeInsets.all(12),
        decoration: BoxDecoration(
          color: const Color(0xFFEFF4FF).withValues(alpha: 0.5),
          borderRadius: BorderRadius.circular(12),
        ),
        child: Column(
          children: [
            Expanded(
              child: CustomPaint(
                size: Size.infinite,
                painter: _ParetoChartPainter(items: _data.paretoItems),
              ),
            ),
            const SizedBox(height: 6),
            Directionality(
              textDirection: TextDirection.rtl,
              child: Row(
                mainAxisAlignment: MainAxisAlignment.spaceAround,
                children: _data.paretoItems.map((item) {
                  return Expanded(
                    child: Text(
                      item.label,
                      textAlign: TextAlign.center,
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style: const TextStyle(fontSize: 9, color: Color(0xFF64748B)),
                    ),
                  );
                }).toList(),
              ),
            ),
          ],
        ),
      ),
    );
  }

  // =========================================================================
  // CARD 18: Bullet Chart (مخطط الرصاصة)
  // =========================================================================

  Widget _buildCard18BulletChart() {
    return _buildCardBase(
      numberLabel: '18 • مخطط الرصاصة (Bullet)',
      title: 'الأداء مقارنة بالمستهدف',
      trailing: const Text(
        'مؤشر الإنجاز',
        style: TextStyle(fontSize: 11, fontWeight: FontWeight.bold, color: Color(0xFF006C49)),
      ),
      content: Container(
        padding: const EdgeInsets.all(14),
        decoration: BoxDecoration(
          color: const Color(0xFFEFF4FF).withValues(alpha: 0.5),
          borderRadius: BorderRadius.circular(12),
        ),
        child: Column(
          children: [
            _buildBulletMetric(
              title: _data.bullet1.title,
              ratioStr: _data.bullet1.ratioStr,
              actualWidthFactor: _data.bullet1.actualWidthFactor,
              targetMarkerFactor: _data.bullet1.targetMarkerFactor,
              targetLabel: _data.bullet1.targetLabel,
              barColor: _data.bullet1.barColor,
            ),
            const SizedBox(height: 14),
            _buildBulletMetric(
              title: _data.bullet2.title,
              ratioStr: _data.bullet2.ratioStr,
              actualWidthFactor: _data.bullet2.actualWidthFactor,
              targetMarkerFactor: _data.bullet2.targetMarkerFactor,
              targetLabel: _data.bullet2.targetLabel,
              barColor: _data.bullet2.barColor,
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildBulletMetric({
    required String title,
    required String ratioStr,
    required double actualWidthFactor,
    required double targetMarkerFactor,
    required String targetLabel,
    required Color barColor,
  }) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        Row(
          mainAxisAlignment: MainAxisAlignment.spaceBetween,
          children: [
            Expanded(
              child: Text(
                title,
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
                style: const TextStyle(fontSize: 11, fontWeight: FontWeight.w600, color: Color(0xFF0B1C30)),
              ),
            ),
            const SizedBox(width: 8),
            Text(ratioStr, style: const TextStyle(fontSize: 11, fontWeight: FontWeight.bold, color: Color(0xFF0F766E))),
          ],
        ),
        const SizedBox(height: 6),
        Container(
          height: 26,
          decoration: BoxDecoration(
            color: const Color(0xFFE2E8F0),
            borderRadius: BorderRadius.circular(4),
          ),
          child: Stack(
            alignment: Alignment.centerRight,
            children: [
              Positioned.fill(
                child: Row(
                  children: [
                    Expanded(child: Container(color: Colors.black.withValues(alpha: 0.08))),
                    Expanded(child: Container(color: Colors.black.withValues(alpha: 0.04))),
                    Expanded(child: Container(color: Colors.transparent)),
                  ],
                ),
              ),
              Align(
                alignment: Alignment.centerRight,
                child: FractionallySizedBox(
                  widthFactor: actualWidthFactor,
                  child: Container(
                    height: 12,
                    decoration: BoxDecoration(
                      color: barColor,
                      borderRadius: const BorderRadius.horizontal(left: Radius.circular(2)),
                    ),
                  ),
                ),
              ),
              Positioned(
                right: (targetMarkerFactor * 260).clamp(0.0, 300.0),
                top: 2,
                bottom: 2,
                child: Container(
                  width: 3,
                  color: const Color(0xFFBA1A1A),
                ),
              ),
            ],
          ),
        ),
        const SizedBox(height: 4),
        Row(
          mainAxisAlignment: MainAxisAlignment.spaceBetween,
          children: [
            const Flexible(child: Text('ضعيف', style: TextStyle(fontSize: 9, color: Color(0xFF64748B)))),
            const Flexible(child: Text('مقبول', style: TextStyle(fontSize: 9, color: Color(0xFF64748B)))),
            Flexible(child: Text(targetLabel, style: const TextStyle(fontSize: 9, fontWeight: FontWeight.bold, color: Color(0xFFBA1A1A)))),
            const Flexible(child: Text('ممتاز', style: TextStyle(fontSize: 9, color: Color(0xFF64748B)))),
          ],
        ),
      ],
    );
  }

  // ==========================================
  // 4. Top Performing Products Section
  // ==========================================

  Widget _buildTopPerformingProductsSection() {
    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(16),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withValues(alpha: 0.03),
            blurRadius: 8,
            offset: const Offset(0, 2),
          ),
        ],
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              const Expanded(
                child: Text(
                  'أفضل المنتجات أداءً',
                  overflow: TextOverflow.ellipsis,
                  style: TextStyle(
                    fontSize: 16,
                    fontWeight: FontWeight.bold,
                    color: Color(0xFF0B1C30),
                  ),
                ),
              ),
              const SizedBox(width: 8),
              InkWell(
                onTap: () {},
                child: Row(
                  mainAxisSize: MainAxisSize.min,
                  children: const [
                    Text(
                      'عرض الكل',
                      style: TextStyle(
                        fontSize: 12,
                        fontWeight: FontWeight.w600,
                        color: Color(0xFF005C55),
                      ),
                    ),
                    SizedBox(width: 2),
                    Icon(Icons.arrow_back, size: 14, color: Color(0xFF005C55)),
                  ],
                ),
              ),
            ],
          ),
          const SizedBox(height: 12),
          ..._data.topPerformingProducts.map((p) => Padding(
            padding: const EdgeInsets.only(bottom: 10),
            child: Container(
              padding: const EdgeInsets.all(12),
              decoration: BoxDecoration(
                color: const Color(0xFFEFF4FF),
                borderRadius: BorderRadius.circular(12),
              ),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      Expanded(
                        child: Row(
                          children: [
                            Container(
                              width: 22,
                              height: 22,
                              decoration: BoxDecoration(
                                color: p.rank == 1 ? const Color(0xFF005C55) : const Color(0xFFDCE9FF),
                                borderRadius: BorderRadius.circular(6),
                              ),
                              alignment: Alignment.center,
                              child: Text(
                                '${p.rank}',
                                style: TextStyle(
                                  fontSize: 11,
                                  fontWeight: FontWeight.bold,
                                  color: p.rank == 1 ? Colors.white : const Color(0xFF0B1C30),
                                ),
                              ),
                            ),
                            const SizedBox(width: 8),
                            Expanded(
                              child: Text(
                                p.name,
                                maxLines: 1,
                                overflow: TextOverflow.ellipsis,
                                style: const TextStyle(
                                  fontSize: 13,
                                  fontWeight: FontWeight.w600,
                                  color: Color(0xFF0B1C30),
                                ),
                              ),
                            ),
                          ],
                        ),
                      ),
                      const SizedBox(width: 8),
                      Text(
                        p.revenue,
                        style: const TextStyle(
                          fontSize: 13,
                          fontWeight: FontWeight.bold,
                          color: Color(0xFF005C55),
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: 6),
                  Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      Flexible(
                        child: Text(
                          p.unitsSold,
                          style: const TextStyle(fontSize: 11, color: Color(0xFF64748B)),
                          overflow: TextOverflow.ellipsis,
                        ),
                      ),
                      const SizedBox(width: 8),
                      Text(
                        '${(p.shareRatio * 100).round()}% من الحصة',
                        style: const TextStyle(
                          fontSize: 11,
                          fontWeight: FontWeight.w600,
                          color: Color(0xFF006C49),
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: 6),
                  ClipRRect(
                    borderRadius: BorderRadius.circular(4),
                    child: Container(
                      height: 6,
                      color: const Color(0xFFD3E4FE),
                      child: Align(
                        alignment: Alignment.centerRight,
                        child: FractionallySizedBox(
                          widthFactor: p.shareRatio.clamp(0.05, 1.0),
                          child: Container(color: p.barColor),
                        ),
                      ),
                    ),
                  ),
                ],
              ),
            ),
          )),
        ],
      ),
    );
  }

  // ==========================================
  // 5. Inventory Overview Card
  // ==========================================

  Widget _buildInventoryOverviewCard() {
    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(16),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withValues(alpha: 0.03),
            blurRadius: 8,
            offset: const Offset(0, 2),
          ),
        ],
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: const [
                    Text(
                      'نظرة عامة على المخزون',
                      style: TextStyle(
                        fontSize: 16,
                        fontWeight: FontWeight.bold,
                        color: Color(0xFF0B1C30),
                      ),
                    ),
                    SizedBox(height: 2),
                    Text(
                      'الرصيد المسجل وفق أحدث البيانات المتاحة',
                      style: TextStyle(
                        fontSize: 12,
                        color: Color(0xFF64748B),
                      ),
                    ),
                  ],
                ),
              ),
              const SizedBox(width: 8),
              Container(
                width: 36,
                height: 36,
                decoration: BoxDecoration(
                  color: const Color(0xFFE5EEFF),
                  borderRadius: BorderRadius.circular(10),
                ),
                child: const Icon(Icons.warehouse_outlined, size: 20, color: Color(0xFF005C55)),
              ),
            ],
          ),
          const SizedBox(height: 12),
          Row(
            children: [
              Expanded(
                child: Container(
                  padding: const EdgeInsets.all(12),
                  decoration: BoxDecoration(
                    color: const Color(0xFFEFF4FF),
                    borderRadius: BorderRadius.circular(12),
                  ),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      const Text('المنتجات المسجلة', style: TextStyle(fontSize: 11, color: Color(0xFF64748B))),
                      const SizedBox(height: 4),
                      Text(
                        '${_data.inventoryProductsCount}',
                        style: const TextStyle(fontSize: 20, fontWeight: FontWeight.bold, color: Color(0xFF0B1C30)),
                      ),
                      const SizedBox(height: 2),
                      const Text('مستقرة في المستودع', style: TextStyle(fontSize: 11, fontWeight: FontWeight.w500, color: Color(0xFF006C49))),
                    ],
                  ),
                ),
              ),
              const SizedBox(width: 8),
              Expanded(
                child: Container(
                  padding: const EdgeInsets.all(12),
                  decoration: BoxDecoration(
                    color: const Color(0xFFFFDAD6).withValues(alpha: 0.4),
                    borderRadius: BorderRadius.circular(12),
                  ),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      const Text('تتطلب المراجعة', style: TextStyle(fontSize: 11, color: Color(0xFF93000A))),
                      const SizedBox(height: 4),
                      Text(
                        '${_data.inventoryReviewCount}',
                        style: const TextStyle(fontSize: 20, fontWeight: FontWeight.bold, color: Color(0xFFBA1A1A)),
                      ),
                      const SizedBox(height: 2),
                      const Text('نفاذ وشيك أو منخفض', style: TextStyle(fontSize: 11, fontWeight: FontWeight.w500, color: Color(0xFF93000A))),
                    ],
                  ),
                ),
              ),
            ],
          ),
          const SizedBox(height: 12),
          OutlinedButton.icon(
            onPressed: () {},
            icon: const Icon(Icons.inventory_2_outlined, size: 18, color: Color(0xFF005C55)),
            label: const Text(
              'عرض تفاصيل المخزون',
              style: TextStyle(
                fontSize: 13,
                fontWeight: FontWeight.bold,
                color: Color(0xFF005C55),
              ),
            ),
            style: OutlinedButton.styleFrom(
              backgroundColor: const Color(0xFFE5EEFF),
              side: BorderSide.none,
              shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
              minimumSize: const Size.fromHeight(44),
            ),
          ),
        ],
      ),
    );
  }

  // ==========================================
  // 6. AI Alerts & Recommendations Card
  // ==========================================

  Widget _buildAiAlertsRecommendationsCard() {
    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(16),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withValues(alpha: 0.03),
            blurRadius: 8,
            offset: const Offset(0, 2),
          ),
        ],
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Row(
            children: const [
              Icon(Icons.auto_awesome, size: 20, color: Color(0xFF005C55)),
              SizedBox(width: 8),
              Expanded(
                child: Text(
                  'تنبيهات وتوصيات الذكاء الاصطناعي',
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: TextStyle(
                    fontSize: 15,
                    fontWeight: FontWeight.bold,
                    color: Color(0xFF0B1C30),
                  ),
                ),
              ),
            ],
          ),
          const SizedBox(height: 12),
          // Priority Alert
          Container(
            padding: const EdgeInsets.all(12),
            decoration: BoxDecoration(
              color: const Color(0xFFFFDAD6).withValues(alpha: 0.3),
              borderRadius: BorderRadius.circular(12),
            ),
            child: Row(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Container(
                  width: 28,
                  height: 28,
                  decoration: BoxDecoration(
                    color: const Color(0xFFBA1A1A),
                    borderRadius: BorderRadius.circular(8),
                  ),
                  child: const Icon(Icons.warning_amber_rounded, size: 16, color: Colors.white),
                ),
                const SizedBox(width: 10),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Row(
                        mainAxisAlignment: MainAxisAlignment.spaceBetween,
                        children: const [
                          Text('تنبيه ذو أولوية', style: TextStyle(fontSize: 12, fontWeight: FontWeight.bold, color: Color(0xFF93000A))),
                          Text('-18%', style: TextStyle(fontSize: 12, fontWeight: FontWeight.bold, color: Color(0xFFBA1A1A))),
                        ],
                      ),
                      const SizedBox(height: 4),
                      Text(
                        _data.aiPriorityAlertText,
                        style: const TextStyle(fontSize: 12, color: Color(0xFF3E4947), height: 1.3),
                      ),
                    ],
                  ),
                ),
              ],
            ),
          ),
          const SizedBox(height: 10),
          // Actionable Recommendation
          Container(
            padding: const EdgeInsets.all(12),
            decoration: BoxDecoration(
              color: const Color(0xFFEFF4FF),
              borderRadius: BorderRadius.circular(12),
            ),
            child: Row(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Container(
                  width: 28,
                  height: 28,
                  decoration: BoxDecoration(
                    color: const Color(0xFF006C49),
                    borderRadius: BorderRadius.circular(8),
                  ),
                  child: const Icon(Icons.lightbulb_outline, size: 16, color: Colors.white),
                ),
                const SizedBox(width: 10),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      const Text('توصية زيادة الإيراد', style: TextStyle(fontSize: 12, fontWeight: FontWeight.bold, color: Color(0xFF005C55))),
                      const SizedBox(height: 4),
                      Text(
                        _data.aiRecommendationText,
                        style: const TextStyle(fontSize: 12, color: Color(0xFF3E4947), height: 1.3),
                      ),
                    ],
                  ),
                ),
              ],
            ),
          ),
          const SizedBox(height: 12),
          OutlinedButton.icon(
            onPressed: () {},
            icon: const Icon(Icons.read_more, size: 18, color: Color(0xFF0B1C30)),
            label: const Text(
              'عرض كافة التنبيهات والتوصيات',
              style: TextStyle(
                fontSize: 13,
                fontWeight: FontWeight.bold,
                color: Color(0xFF0B1C30),
              ),
            ),
            style: OutlinedButton.styleFrom(
              backgroundColor: const Color(0xFFE5EEFF),
              side: BorderSide.none,
              shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
              minimumSize: const Size.fromHeight(44),
            ),
          ),
        ],
      ),
    );
  }

  // ==========================================
  // 7. Data Quality Summary Card
  // ==========================================

  Widget _buildDataQualitySummaryCard() {
    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(16),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withValues(alpha: 0.03),
            blurRadius: 8,
            offset: const Offset(0, 2),
          ),
        ],
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Expanded(
                child: Row(
                  children: const [
                    Icon(Icons.verified_user_outlined, size: 20, color: Color(0xFF006C49)),
                    SizedBox(width: 8),
                    Expanded(
                      child: Text(
                        'ملخص جودة البيانات',
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                        style: TextStyle(fontSize: 15, fontWeight: FontWeight.bold, color: Color(0xFF0B1C30)),
                      ),
                    ),
                  ],
                ),
              ),
              const SizedBox(width: 8),
              Text(
                'دقة ${_data.dataHealth.toStringAsFixed(1)}%',
                style: const TextStyle(fontSize: 12, fontWeight: FontWeight.bold, color: Color(0xFF006C49)),
              ),
            ],
          ),
          const SizedBox(height: 12),
          Wrap(
            spacing: 8,
            runSpacing: 8,
            children: [
              _buildQualityPill(Icons.task_alt, '${DashboardChartData.formatWithCommas(_data.totalRows)} سطر معالج', const Color(0xFF005C55)),
              _buildQualityPill(Icons.view_column_outlined, '${_data.totalColumns} عمود مكتشف', const Color(0xFF005C55)),
              _buildQualityPill(Icons.done_all, '0 تكرارات غير مسجلة', const Color(0xFF006C49), bgColor: const Color(0xFF6FFBBE).withValues(alpha: 0.4)),
            ],
          ),
          const SizedBox(height: 10),
          Center(
            child: TextButton.icon(
              onPressed: () {},
              icon: const Icon(Icons.chevron_left, size: 16, color: Color(0xFF005C55)),
              label: const Text(
                'عرض تفاصيل جودة البيانات والتحقق',
                style: TextStyle(fontSize: 12, fontWeight: FontWeight.bold, color: Color(0xFF005C55)),
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildQualityPill(IconData icon, String text, Color iconColor, {Color? bgColor}) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 6),
      decoration: BoxDecoration(
        color: bgColor ?? const Color(0xFFEFF4FF),
        borderRadius: BorderRadius.circular(10),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          Icon(icon, size: 14, color: iconColor),
          const SizedBox(width: 4),
          Text(
            text,
            style: TextStyle(
              fontSize: 11,
              fontWeight: FontWeight.w600,
              color: bgColor != null ? const Color(0xFF005236) : const Color(0xFF0B1C30),
            ),
          ),
        ],
      ),
    );
  }

  // ==========================================
  // 8. Bottom Action Button
  // ==========================================

  Widget _buildBottomActionCard() {
    return ElevatedButton.icon(
      onPressed: widget.onImportNewFile ?? widget.onBack,
      icon: const Icon(Icons.upload_file, size: 20, color: Colors.white),
      label: const Text(
        'رفع ملف جديد / تحليل آخر',
        style: TextStyle(fontSize: 14, fontWeight: FontWeight.bold, color: Colors.white),
      ),
      style: ElevatedButton.styleFrom(
        backgroundColor: const Color(0xFF005C55),
        elevation: 2,
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
        minimumSize: const Size.fromHeight(48),
      ),
    );
  }

  // ==========================================
  // Bottom AI Helper Banner
  // ==========================================

  Widget _buildAiHelperBanner() {
    return Container(
      padding: const EdgeInsets.all(14),
      decoration: BoxDecoration(
        color: const Color(0xFF0F766E).withValues(alpha: 0.08),
        borderRadius: BorderRadius.circular(16),
        border: Border.all(color: const Color(0xFF0F766E).withValues(alpha: 0.15)),
      ),
      child: Row(
        children: [
          Container(
            width: 38,
            height: 38,
            decoration: BoxDecoration(
              color: const Color(0xFF0F766E),
              borderRadius: BorderRadius.circular(10),
            ),
            child: const Icon(Icons.auto_awesome, color: Colors.white, size: 20),
          ),
          const SizedBox(width: 12),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: const [
                Text(
                  'هل تحتاج مخططاً مخصصاً؟',
                  style: TextStyle(fontSize: 13, fontWeight: FontWeight.bold, color: Color(0xFF0B1C30)),
                ),
                SizedBox(height: 2),
                Text(
                  'اطلب من الذكاء الاصطناعي توليد أي نمط تحليلي لبياناتك',
                  style: TextStyle(fontSize: 10, color: Color(0xFF64748B)),
                ),
              ],
            ),
          ),
          const SizedBox(width: 8),
          ElevatedButton(
            onPressed: () {},
            style: ElevatedButton.styleFrom(
              backgroundColor: const Color(0xFF0F766E),
              foregroundColor: Colors.white,
              elevation: 0,
              padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 8),
              shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(8)),
            ),
            child: const Text('توليد', style: TextStyle(fontSize: 11, fontWeight: FontWeight.bold)),
          ),
        ],
      ),
    );
  }

  // ==========================================
  // Bottom Navigation Bar
  // ==========================================

  Widget _buildBottomNavBar() {
    return Container(
      decoration: BoxDecoration(
        color: Colors.white.withValues(alpha: 0.96),
        border: const Border(top: BorderSide(color: Color(0xFFE2E8F0), width: 1)),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withValues(alpha: 0.04),
            blurRadius: 8,
            offset: const Offset(0, -2),
          ),
        ],
      ),
      child: SafeArea(
        top: false,
        child: SizedBox(
          height: 60,
          child: Row(
            mainAxisAlignment: MainAxisAlignment.spaceAround,
            children: [
              _buildNavItem(0, Icons.insights, 'التحليل'),
              _buildNavItem(1, Icons.point_of_sale, 'المبيعات'),
              _buildNavItem(2, Icons.inventory_2_outlined, 'المخزون'),
              _buildNavItem(3, Icons.notifications_none, 'التنبيهات'),
              _buildNavItem(4, Icons.tune, 'المزيد'),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildNavItem(int index, IconData icon, String label) {
    final isSelected = _currentNavIndex == index;
    return InkWell(
      onTap: () {
        setState(() => _currentNavIndex = index);
      },
      child: SizedBox(
        width: 60,
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Icon(
              icon,
              size: 22,
              color: isSelected ? const Color(0xFF005C55) : const Color(0xFF64748B),
            ),
            const SizedBox(height: 3),
            Text(
              label,
              style: TextStyle(
                fontSize: 10,
                fontWeight: isSelected ? FontWeight.bold : FontWeight.w500,
                color: isSelected ? const Color(0xFF005C55) : const Color(0xFF64748B),
              ),
            ),
          ],
        ),
      ),
    );
  }
}

// Supporting Category Filter Item Model
class _CategoryFilterItem {
  final String id;
  final String label;
  const _CategoryFilterItem({required this.id, required this.label});
}

// =========================================================================
// CUSTOM PAINTERS FOR THE 18 CHARTS
// =========================================================================

/// 01. Line Chart Painter
class _LineChartPainter extends CustomPainter {
  final List<double> normPoints;
  final int peakIdx;
  final String peakTooltip;

  _LineChartPainter({
    required this.normPoints,
    required this.peakIdx,
    required this.peakTooltip,
  });

  @override
  void paint(Canvas canvas, Size size) {
    final gridPaint = Paint()
      ..color = const Color(0xFFCBD5E1)
      ..strokeWidth = 1
      ..style = PaintingStyle.stroke;

    for (double y in [0.2, 0.5, 0.8]) {
      canvas.drawLine(Offset(0, size.height * y), Offset(size.width, size.height * y), gridPaint);
    }

    if (normPoints.isEmpty) return;

    final count = normPoints.length;
    final slotW = size.width / (count > 1 ? (count - 1) : 1);
    final points = <Offset>[];

    for (int i = 0; i < count; i++) {
      final x = (i * slotW).clamp(0.0, size.width);
      final y = (normPoints[i] * size.height).clamp(10.0, size.height - 10.0);
      points.add(Offset(x, y));
    }

    final path = Path()..moveTo(points[0].dx, points[0].dy);
    for (int i = 0; i < points.length - 1; i++) {
      final p0 = points[i];
      final p1 = points[i + 1];
      final midX = (p0.dx + p1.dx) / 2;
      path.cubicTo(midX, p0.dy, midX, p1.dy, p1.dx, p1.dy);
    }

    final linePaint = Paint()
      ..color = const Color(0xFF0F766E)
      ..strokeWidth = 3
      ..style = PaintingStyle.stroke
      ..strokeCap = StrokeCap.round;

    canvas.drawPath(path, linePaint);

    final fillPaint = Paint()..color = Colors.white;
    final strokePaint = Paint()
      ..color = const Color(0xFF0F766E)
      ..strokeWidth = 2
      ..style = PaintingStyle.stroke;

    for (int i = 0; i < points.length; i++) {
      if (i == peakIdx) continue;
      canvas.drawCircle(points[i], 3.5, fillPaint);
      canvas.drawCircle(points[i], 3.5, strokePaint);
    }

    if (peakIdx >= 0 && peakIdx < points.length) {
      final peakPoint = points[peakIdx];
      final peakHaloPaint = Paint()..color = const Color(0xFFA3FAEF);
      final peakCenterPaint = Paint()..color = const Color(0xFF005C55);
      canvas.drawCircle(peakPoint, 6, peakHaloPaint);
      canvas.drawCircle(peakPoint, 4, peakCenterPaint);

      final tooltipRect = RRect.fromRectAndRadius(
        Rect.fromCenter(center: Offset(peakPoint.dx.clamp(55.0, size.width - 55.0), peakPoint.dy - 22), width: 110, height: 20),
        const Radius.circular(4),
      );
      final tooltipPaint = Paint()..color = const Color(0xFF0B1C30);
      canvas.drawRRect(tooltipRect, tooltipPaint);

      final arrowPath = Path()
        ..moveTo(peakPoint.dx - 4, peakPoint.dy - 12)
        ..lineTo(peakPoint.dx + 4, peakPoint.dy - 12)
        ..lineTo(peakPoint.dx, peakPoint.dy - 8)
        ..close();
      canvas.drawPath(arrowPath, tooltipPaint);

      final textPainter = TextPainter(
        text: TextSpan(
          text: peakTooltip,
          style: const TextStyle(color: Colors.white, fontSize: 8, fontWeight: FontWeight.bold),
        ),
        textDirection: TextDirection.rtl,
      )..layout();
      textPainter.paint(canvas, Offset(peakPoint.dx.clamp(55.0, size.width - 55.0) - (textPainter.width / 2), peakPoint.dy - 31));
    }
  }

  @override
  bool shouldRepaint(covariant _LineChartPainter oldDelegate) => true;
}

/// 02. Area Chart Painter
class _AreaChartPainter extends CustomPainter {
  final List<double> normPoints;

  _AreaChartPainter({required this.normPoints});

  @override
  void paint(Canvas canvas, Size size) {
    final gridPaint = Paint()
      ..color = const Color(0xFFCBD5E1)
      ..strokeWidth = 1
      ..style = PaintingStyle.stroke;

    canvas.drawLine(Offset(0, size.height * 0.3), Offset(size.width, size.height * 0.3), gridPaint);
    canvas.drawLine(Offset(0, size.height * 0.7), Offset(size.width, size.height * 0.7), gridPaint);

    if (normPoints.isEmpty) return;

    final count = normPoints.length;
    final slotW = size.width / (count > 1 ? (count - 1) : 1);
    final points = <Offset>[];

    for (int i = 0; i < count; i++) {
      final x = (i * slotW).clamp(0.0, size.width);
      final y = (normPoints[i] * size.height).clamp(10.0, size.height - 10.0);
      points.add(Offset(x, y));
    }

    final areaPath = Path()..moveTo(points[0].dx, size.height);
    areaPath.lineTo(points[0].dx, points[0].dy);

    for (int i = 0; i < points.length - 1; i++) {
      final p0 = points[i];
      final p1 = points[i + 1];
      final midX = (p0.dx + p1.dx) / 2;
      areaPath.cubicTo(midX, p0.dy, midX, p1.dy, p1.dx, p1.dy);
    }
    areaPath.lineTo(points.last.dx, size.height);
    areaPath.close();

    final gradientPaint = Paint()
      ..shader = LinearGradient(
        begin: Alignment.topCenter,
        end: Alignment.bottomCenter,
        colors: [
          const Color(0xFF0F766E).withValues(alpha: 0.4),
          const Color(0xFF0F766E).withValues(alpha: 0.0),
        ],
      ).createShader(Rect.fromLTWH(0, 0, size.width, size.height));

    canvas.drawPath(areaPath, gradientPaint);

    final strokePath = Path()..moveTo(points[0].dx, points[0].dy);
    for (int i = 0; i < points.length - 1; i++) {
      final p0 = points[i];
      final p1 = points[i + 1];
      final midX = (p0.dx + p1.dx) / 2;
      strokePath.cubicTo(midX, p0.dy, midX, p1.dy, p1.dx, p1.dy);
    }

    final strokePaint = Paint()
      ..color = const Color(0xFF0F766E)
      ..strokeWidth = 2.5
      ..style = PaintingStyle.stroke
      ..strokeCap = StrokeCap.round;

    canvas.drawPath(strokePath, strokePaint);
  }

  @override
  bool shouldRepaint(covariant _AreaChartPainter oldDelegate) => true;
}

/// 03. Combined Chart Painter
class _CombinedChartPainter extends CustomPainter {
  final List<double> barHeights;
  final List<double> margins;
  final String badge;

  _CombinedChartPainter({required this.barHeights, required this.margins, required this.badge});

  @override
  void paint(Canvas canvas, Size size) {
    final barPaint = Paint()..color = const Color(0xFF0F766E).withValues(alpha: 0.85);
    final count = barHeights.length;
    final slotWidth = size.width / count;
    const barWidth = 24.0;

    final linePoints = <Offset>[];

    for (int i = 0; i < count; i++) {
      final cx = slotWidth * i + (slotWidth / 2);
      final bHeight = size.height * barHeights[i];
      final top = size.height - bHeight;

      final rrect = RRect.fromRectAndRadius(
        Rect.fromLTWH(cx - (barWidth / 2), top, barWidth, bHeight),
        const Radius.circular(3),
      );
      canvas.drawRRect(rrect, barPaint);

      final mVal = i < margins.length ? margins[i] : 0.30;
      final marginY = size.height - (size.height * (mVal * 0.8 + 0.15));
      linePoints.add(Offset(cx, marginY));
    }

    final linePath = Path()..moveTo(linePoints[0].dx, linePoints[0].dy);
    for (int i = 1; i < linePoints.length; i++) {
      linePath.lineTo(linePoints[i].dx, linePoints[i].dy);
    }

    final marginLinePaint = Paint()
      ..color = const Color(0xFF006C49)
      ..strokeWidth = 2.5
      ..style = PaintingStyle.stroke
      ..strokeCap = StrokeCap.round;

    canvas.drawPath(linePath, marginLinePaint);

    final whiteFill = Paint()..color = Colors.white;
    final greenStroke = Paint()
      ..color = const Color(0xFF006C49)
      ..strokeWidth = 2
      ..style = PaintingStyle.stroke;

    for (int i = 0; i < linePoints.length; i++) {
      canvas.drawCircle(linePoints[i], 3.5, whiteFill);
      canvas.drawCircle(linePoints[i], 3.5, greenStroke);
    }

    if (linePoints.length >= 3) {
      final q3Point = linePoints[2];
      final badgePainter = TextPainter(
        text: TextSpan(
          text: badge,
          style: const TextStyle(color: Color(0xFF006C49), fontSize: 9, fontWeight: FontWeight.bold),
        ),
        textDirection: TextDirection.ltr,
      )..layout();
      badgePainter.paint(canvas, Offset(q3Point.dx - (badgePainter.width / 2), q3Point.dy - 15));
    }
  }

  @override
  bool shouldRepaint(covariant _CombinedChartPainter oldDelegate) => true;
}

/// 09. Donut Chart Painter
class _DonutChartPainter extends CustomPainter {
  final List<DonutSegmentData> segments;

  _DonutChartPainter({required this.segments});

  @override
  void paint(Canvas canvas, Size size) {
    final center = Offset(size.width / 2, size.height / 2);
    final radius = size.width / 2 - 10;
    const strokeWidth = 14.0;

    final bgPaint = Paint()
      ..color = const Color(0xFFE2E8F0)
      ..style = PaintingStyle.stroke
      ..strokeWidth = strokeWidth;
    canvas.drawCircle(center, radius, bgPaint);

    double startAngle = -math.pi / 2;
    for (final seg in segments) {
      final sweepAngle = seg.pct * 2 * math.pi;
      final paint = Paint()
        ..color = seg.color
        ..style = PaintingStyle.stroke
        ..strokeWidth = strokeWidth
        ..strokeCap = StrokeCap.butt;

      canvas.drawArc(
        Rect.fromCircle(center: center, radius: radius),
        startAngle,
        sweepAngle,
        false,
        paint,
      );
      startAngle += sweepAngle;
    }
  }

  @override
  bool shouldRepaint(covariant _DonutChartPainter oldDelegate) => true;
}

/// 10. Pie Chart Painter
class _PieChartPainter extends CustomPainter {
  final List<PieSegmentData> segments;

  _PieChartPainter({required this.segments});

  @override
  void paint(Canvas canvas, Size size) {
    final center = Offset(size.width / 2, size.height / 2);
    final radius = size.width / 2;

    double startAngle = -math.pi / 2;
    for (final slice in segments) {
      final sweepAngle = slice.pct * 2 * math.pi;
      final paint = Paint()
        ..color = slice.color
        ..style = PaintingStyle.fill;

      canvas.drawArc(
        Rect.fromCircle(center: center, radius: radius),
        startAngle,
        sweepAngle,
        true,
        paint,
      );
      startAngle += sweepAngle;
    }
  }

  @override
  bool shouldRepaint(covariant _PieChartPainter oldDelegate) => true;
}

/// 13. Scatter Plot Painter
class _ScatterPlotPainter extends CustomPainter {
  final List<Offset> points;

  _ScatterPlotPainter({required this.points});

  @override
  void paint(Canvas canvas, Size size) {
    final axisPaint = Paint()
      ..color = const Color(0xFFCBD5E1)
      ..strokeWidth = 1;
    canvas.drawLine(const Offset(20, 10), Offset(20, size.height - 15), axisPaint);
    canvas.drawLine(Offset(20, size.height - 15), Offset(size.width - 10, size.height - 15), axisPaint);

    final trendPaint = Paint()
      ..color = const Color(0xFFBDC9C6)
      ..strokeWidth = 1.5
      ..style = PaintingStyle.stroke;
    canvas.drawLine(const Offset(30, 20), Offset(size.width - 20, size.height - 20), trendPaint);

    final dotPaint = Paint()..color = const Color(0xFF0F766E).withValues(alpha: 0.85);
    for (final pt in points) {
      final pScaled = Offset(
        (pt.dx / 320) * (size.width - 30) + 20,
        (pt.dy / 120) * (size.height - 30) + 10,
      );
      canvas.drawCircle(pScaled, 4.5, dotPaint);
    }
  }

  @override
  bool shouldRepaint(covariant _ScatterPlotPainter oldDelegate) => true;
}

/// 15. Box Plot Painter
class _BoxPlotPainter extends CustomPainter {
  final double whiskerStart;
  final double whiskerEnd;
  final double boxStart;
  final double boxWidth;
  final double medianPos;
  final List<double> outliers;
  final Color boxColor;

  _BoxPlotPainter({
    required this.whiskerStart,
    required this.whiskerEnd,
    required this.boxStart,
    required this.boxWidth,
    required this.medianPos,
    required this.outliers,
    required this.boxColor,
  });

  @override
  void paint(Canvas canvas, Size size) {
    final scale = size.width / 300.0;
    final cy = size.height / 2;

    final linePaint = Paint()
      ..color = boxColor
      ..strokeWidth = 1.5;

    canvas.drawLine(Offset(whiskerStart * scale, cy), Offset(whiskerEnd * scale, cy), linePaint);
    canvas.drawLine(Offset(whiskerStart * scale, cy - 8), Offset(whiskerStart * scale, cy + 8), linePaint);
    canvas.drawLine(Offset(whiskerEnd * scale, cy - 8), Offset(whiskerEnd * scale, cy + 8), linePaint);

    final boxRect = Rect.fromLTWH(boxStart * scale, cy - 12, boxWidth * scale, 24);
    final boxFill = Paint()..color = const Color(0xFFE5EEFF);
    final boxStroke = Paint()
      ..color = boxColor
      ..style = PaintingStyle.stroke
      ..strokeWidth = 1.5;
    canvas.drawRRect(RRect.fromRectAndRadius(boxRect, const Radius.circular(2)), boxFill);
    canvas.drawRRect(RRect.fromRectAndRadius(boxRect, const Radius.circular(2)), boxStroke);

    final medianPaint = Paint()
      ..color = boxColor
      ..strokeWidth = 2.5;
    canvas.drawLine(Offset(medianPos * scale, cy - 12), Offset(medianPos * scale, cy + 12), medianPaint);

    final outlierPaint = Paint()..color = const Color(0xFFBA1A1A);
    for (final outlier in outliers) {
      canvas.drawCircle(Offset(outlier * scale, cy), 3, outlierPaint);
    }
  }

  @override
  bool shouldRepaint(covariant _BoxPlotPainter oldDelegate) => true;
}

/// 17. Pareto Chart Painter
class _ParetoChartPainter extends CustomPainter {
  final List<ParetoItem> items;

  _ParetoChartPainter({required this.items});

  @override
  void paint(Canvas canvas, Size size) {
    final cutoffPaint = Paint()
      ..color = const Color(0xFFBA1A1A)
      ..strokeWidth = 1.2;
    final cutoffY = size.height * 0.35;
    canvas.drawLine(Offset(0, cutoffY), Offset(size.width, cutoffY), cutoffPaint);

    final labelPainter = TextPainter(
      text: const TextSpan(
        text: 'حد 80%',
        style: TextStyle(color: Color(0xFFBA1A1A), fontSize: 9, fontWeight: FontWeight.bold),
      ),
      textDirection: TextDirection.rtl,
    )..layout();
    labelPainter.paint(canvas, Offset(size.width - labelPainter.width - 4, cutoffY - 14));

    if (items.isEmpty) return;

    final barCount = items.length;
    final slotWidth = size.width / barCount;
    const bWidth = 24.0;
    final barPaint = Paint()..color = const Color(0xFF0F766E).withValues(alpha: 0.85);

    final curvePoints = <Offset>[];
    double cumulative = 0;

    for (int i = 0; i < barCount; i++) {
      final cx = slotWidth * i + (slotWidth / 2);
      final pctFraction = (items[i].pct / 100.0).clamp(0.05, 0.95);
      final bHeight = size.height * pctFraction * 1.5;
      final top = size.height - bHeight.clamp(10.0, size.height - 15.0);

      canvas.drawRRect(
        RRect.fromRectAndRadius(Rect.fromLTWH(cx - (bWidth / 2), top, bWidth, size.height - top), const Radius.circular(2)),
        barPaint,
      );

      cumulative += pctFraction;
      final cy = size.height - (size.height * cumulative.clamp(0.1, 1.0) * 0.88);
      curvePoints.add(Offset(cx, cy));
    }

    final curvePath = Path()..moveTo(curvePoints[0].dx, curvePoints[0].dy);
    for (int i = 1; i < curvePoints.length; i++) {
      curvePath.lineTo(curvePoints[i].dx, curvePoints[i].dy);
    }

    final linePaint = Paint()
      ..color = const Color(0xFF006C49)
      ..strokeWidth = 2.5
      ..style = PaintingStyle.stroke;
    canvas.drawPath(curvePath, linePaint);

    final whitePaint = Paint()..color = Colors.white;
    final greenStroke = Paint()
      ..color = const Color(0xFF006C49)
      ..strokeWidth = 2
      ..style = PaintingStyle.stroke;

    for (int i = 0; i < curvePoints.length; i++) {
      if (i == 2) {
        final redPaint = Paint()..color = const Color(0xFFBA1A1A);
        canvas.drawCircle(curvePoints[i], 4.5, redPaint);
        canvas.drawCircle(curvePoints[i], 4.5, Paint()..color = Colors.white..style = PaintingStyle.stroke..strokeWidth = 1.5);
      } else {
        canvas.drawCircle(curvePoints[i], 3, whitePaint);
        canvas.drawCircle(curvePoints[i], 3, greenStroke);
      }
    }
  }

  @override
  bool shouldRepaint(covariant _ParetoChartPainter oldDelegate) => true;
}

/// Sales Trend Responsive Spline & Gradient Area Painter (الشكل المرفق)
class _SalesTrendPainter extends CustomPainter {
  final bool isMonthly;

  _SalesTrendPainter({this.isMonthly = true});

  @override
  void paint(Canvas canvas, Size size) {
    final double w = size.width;
    final double h = size.height;
    final double scaleX = w / 350.0;
    final double scaleY = h / 140.0;

    // Horizontal Guide lines: dashed at y=30, 75; solid at y=120
    final guidePaint = Paint()
      ..color = const Color(0xFFE5EEFF)
      ..strokeWidth = 1.0;

    void drawDashedLine(double y) {
      double curX = 10 * scaleX;
      final endX = 340 * scaleX;
      const dashW = 4.0;
      const spaceW = 4.0;
      while (curX < endX) {
        canvas.drawLine(
          Offset(curX, y),
          Offset(math.min(curX + dashW, endX), y),
          guidePaint,
        );
        curX += dashW + spaceW;
      }
    }

    drawDashedLine(30 * scaleY);
    drawDashedLine(75 * scaleY);
    // Baseline
    canvas.drawLine(Offset(10 * scaleX, 120 * scaleY), Offset(340 * scaleX, 120 * scaleY), guidePaint);

    // Points in 350x140 viewbox space (from right=Jan to left=Jun)
    final rawPoints = isMonthly
        ? [
            Offset(320 * scaleX, 108 * scaleY),
            Offset(261 * scaleX, 95 * scaleY),
            Offset(202 * scaleX, 82 * scaleY),
            Offset(143 * scaleX, 72 * scaleY),
            Offset(84 * scaleX, 52 * scaleY),
            Offset(25 * scaleX, 24 * scaleY),
          ]
        : [
            Offset(320 * scaleX, 98 * scaleY),
            Offset(261 * scaleX, 88 * scaleY),
            Offset(202 * scaleX, 90 * scaleY),
            Offset(143 * scaleX, 60 * scaleY),
            Offset(84 * scaleX, 45 * scaleY),
            Offset(25 * scaleX, 30 * scaleY),
          ];

    // Spline path from point 0 to point 5
    final path = Path()..moveTo(rawPoints[0].dx, rawPoints[0].dy);
    for (int i = 0; i < rawPoints.length - 1; i++) {
      final p0 = rawPoints[i];
      final p1 = rawPoints[i + 1];
      final midX = (p0.dx + p1.dx) / 2;
      path.cubicTo(midX, p0.dy, midX, p1.dy, p1.dx, p1.dy);
    }

    // Area path under spline down to baseline y = 120
    final areaPath = Path.from(path);
    areaPath.lineTo(rawPoints.last.dx, 120 * scaleY);
    areaPath.lineTo(rawPoints.first.dx, 120 * scaleY);
    areaPath.close();

    final areaPaint = Paint()
      ..shader = const LinearGradient(
        begin: Alignment.topCenter,
        end: Alignment.bottomCenter,
        colors: [
          Color(0x470F766E), // 28% opacity teal
          Color(0x000F766E), // 0% opacity
        ],
      ).createShader(Rect.fromLTWH(0, 24 * scaleY, w, (120 - 24) * scaleY));

    canvas.drawPath(areaPath, areaPaint);

    // Spline stroke line
    final linePaint = Paint()
      ..color = const Color(0xFF005C55)
      ..strokeWidth = 3.0
      ..style = PaintingStyle.stroke
      ..strokeCap = StrokeCap.round
      ..strokeJoin = StrokeJoin.round;
    canvas.drawPath(path, linePaint);

    // White points with teal border for points 0..4
    final fillPaint = Paint()..color = Colors.white;
    final strokePaint = Paint()
      ..color = const Color(0xFF005C55)
      ..strokeWidth = 2.0
      ..style = PaintingStyle.stroke;

    for (int i = 0; i < rawPoints.length - 1; i++) {
      canvas.drawCircle(rawPoints[i], 3.5, fillPaint);
      canvas.drawCircle(rawPoints[i], 3.5, strokePaint);
    }

    // June Peak point (point 5, on the left)
    final peakPt = rawPoints.last;
    final outerHalo = Paint()..color = const Color(0xFF6FFBBE);
    final innerCenter = Paint()..color = const Color(0xFF005C55);
    canvas.drawCircle(peakPt, 6.0, outerHalo);
    canvas.drawCircle(peakPt, 3.5, innerCenter);
  }

  @override
  bool shouldRepaint(covariant _SalesTrendPainter oldDelegate) => oldDelegate.isMonthly != isMonthly;
}
