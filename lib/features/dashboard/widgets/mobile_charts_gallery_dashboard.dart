import 'package:flutter/material.dart';
import '../../../core/models/analysis_result_model.dart';
import '../../analysis/models/dashboard_chart_data.dart';
import '../../analysis/widgets/stockmind_logo_icon.dart';
import 'dashboard_chart_painters.dart';

/// Mobile Dashboard 2: معرض الرسوم البيانية (Charts Gallery for Mobile - 18 Specialized Visualizations)
/// Matches Image 2 precisely.
class MobileChartsGalleryDashboard extends StatefulWidget {
  final AnalysisResultModel? result;
  final DashboardChartData? chartData;
  final VoidCallback? onBack;
  final VoidCallback? onUploadNewFile;
  final ValueChanged<int>? onNavTabChanged;
  final int currentNavIndex;

  const MobileChartsGalleryDashboard({
    super.key,
    this.result,
    this.chartData,
    this.onBack,
    this.onUploadNewFile,
    this.onNavTabChanged,
    this.currentNavIndex = 4, // "المزيد" or custom tab
  });

  @override
  State<MobileChartsGalleryDashboard> createState() =>
      _MobileChartsGalleryDashboardState();
}

class _MobileChartsGalleryDashboardState
    extends State<MobileChartsGalleryDashboard> {
  late DashboardChartData _data;
  String _selectedCategory = 'all';
  late int _navIndex;

  final List<Map<String, String>> _categories = const [
    {'id': 'all', 'label': 'الكل (18)'},
    {'id': 'time', 'label': 'الزمنية'},
    {'id': 'compare', 'label': 'المقارنة'},
    {'id': 'share', 'label': 'المساهمة'},
    {'id': 'rel', 'label': 'العلاقات'},
    {'id': 'advanced', 'label': 'المتقدمة'},
  ];

  @override
  void initState() {
    super.initState();
    _navIndex = widget.currentNavIndex;
    _data = widget.chartData ?? DashboardChartData.fromResult(widget.result);
  }

  @override
  void didUpdateWidget(covariant MobileChartsGalleryDashboard oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (widget.chartData != null) {
      _data = widget.chartData!;
    } else if (oldWidget.result != widget.result) {
      _data = DashboardChartData.fromResult(widget.result);
    }
    if (oldWidget.currentNavIndex != widget.currentNavIndex) {
      _navIndex = widget.currentNavIndex;
    }
  }

  bool _shouldShow(String category) {
    if (_selectedCategory == 'all') return true;
    return _selectedCategory == category;
  }

  @override
  Widget build(BuildContext context) {
    return Directionality(
      textDirection: TextDirection.rtl,
      child: Scaffold(
        backgroundColor: const Color(0xFFF8FAFC),
        body: SafeArea(
          child: Column(
            children: [
              // 1. Top Header Bar
              _buildTopHeader(context),

              // 2. Scrollable Body
              Expanded(
                child: SingleChildScrollView(
                  padding: const EdgeInsets.symmetric(
                    horizontal: 16,
                    vertical: 12,
                  ),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.stretch,
                    children: [
                      // Gallery Title & Subtitle
                      _buildGalleryHeader(),
                      const SizedBox(height: 12),

                      // Horizontal Filter Chips Scroll
                      _buildCategoryFilterBar(),
                      const SizedBox(height: 16),

                      // The 18 Specialized Chart Cards
                      // GROUP A: TIME-SERIES
                      if (_shouldShow('time')) ...[
                        _buildChart01Line(),
                        const SizedBox(height: 14),
                        _buildChart02Area(),
                        const SizedBox(height: 14),
                        _buildChart03Combo(),
                        const SizedBox(height: 14),
                      ],

                      // GROUP B: COMPARISON
                      if (_shouldShow('compare')) ...[
                        _buildChart04VerticalBar(),
                        const SizedBox(height: 14),
                        _buildChart05HorizontalBar(),
                        const SizedBox(height: 14),
                        _buildChart06GroupedBar(),
                        const SizedBox(height: 14),
                        _buildChart07StackedBar(),
                        const SizedBox(height: 14),
                        _buildChart08Stacked100(),
                        const SizedBox(height: 14),
                      ],

                      // GROUP C: COMPOSITION & CONTRIBUTION
                      if (_shouldShow('share')) ...[
                        _buildChart09Donut(),
                        const SizedBox(height: 14),
                        _buildChart10Pie(),
                        const SizedBox(height: 14),
                        _buildChart11Treemap(),
                        const SizedBox(height: 14),
                        _buildChart12Waterfall(),
                        const SizedBox(height: 14),
                      ],

                      // GROUP D: RELATIONSHIP & DISTRIBUTION
                      if (_shouldShow('rel')) ...[
                        _buildChart13Scatter(),
                        const SizedBox(height: 14),
                        _buildChart14Histogram(),
                        const SizedBox(height: 14),
                        _buildChart15BoxPlot(),
                        const SizedBox(height: 14),
                        _buildChart16Heatmap(),
                        const SizedBox(height: 14),
                      ],

                      // GROUP E: ADVANCED ANALYTICS
                      if (_shouldShow('advanced')) ...[
                        _buildChart17Pareto(),
                        const SizedBox(height: 14),
                        _buildChart18Bullet(),
                        const SizedBox(height: 14),
                      ],

                      // Bottom Engine Banner
                      _buildEngineBanner(),
                      const SizedBox(height: 24),
                    ],
                  ),
                ),
              ),

              // 3. Bottom Navigation Bar
              _buildBottomNavigationBar(),
            ],
          ),
        ),
      ),
    );
  }

  // ==========================================
  // TOP HEADER BAR
  // ==========================================
  Widget _buildTopHeader(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 10),
      decoration: const BoxDecoration(
        color: Colors.white,
        border: Border(
          bottom: BorderSide(color: Color(0xFFE2E8F0), width: 1),
        ),
      ),
      child: Row(
        children: [
          // User Avatar
          Container(
            width: 38,
            height: 38,
            decoration: const BoxDecoration(
              color: Color(0xFF005B41),
              shape: BoxShape.circle,
            ),
            child: const Icon(
              Icons.person_outline_rounded,
              color: Colors.white,
              size: 22,
            ),
          ),
          const SizedBox(width: 8),

          // Search button
          IconButton(
            icon: const Icon(Icons.search_rounded,
                color: Color(0xFF475569), size: 22),
            onPressed: () {},
            padding: EdgeInsets.zero,
            constraints: const BoxConstraints(minWidth: 32, minHeight: 32),
          ),

          // Notification Bell
          IconButton(
            icon: const Icon(Icons.notifications_none_rounded,
                color: Color(0xFF475569), size: 22),
            onPressed: () {},
            padding: EdgeInsets.zero,
            constraints: const BoxConstraints(minWidth: 32, minHeight: 32),
          ),

          const Spacer(),

          // Brand Logo & Title
          const Flexible(
            child: FittedBox(
              fit: BoxFit.scaleDown,
              child: Row(
                mainAxisSize: MainAxisSize.min,
                children: [
                  Column(
                    crossAxisAlignment: CrossAxisAlignment.end,
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      Text(
                        'StockMind AI',
                        style: TextStyle(
                          fontSize: 14,
                          fontWeight: FontWeight.w800,
                          color: Color(0xFF0F172A),
                        ),
                      ),
                      Text(
                        'Overview',
                        style: TextStyle(
                          fontSize: 10,
                          color: Color(0xFF64748B),
                        ),
                      ),
                    ],
                  ),
                  SizedBox(width: 8),
                  StockMindLogoIcon(size: 28, borderRadius: 6),
                ],
              ),
            ),
          ),

          const SizedBox(width: 8),

          // Menu button
          IconButton(
            icon: const Icon(Icons.menu_rounded, color: Color(0xFF1E293B)),
            onPressed: () => Scaffold.maybeOf(context)?.openDrawer(),
            padding: EdgeInsets.zero,
            constraints: const BoxConstraints(minWidth: 32, minHeight: 32),
          ),
        ],
      ),
    );
  }

  // ==========================================
  // GALLERY HEADER & FILTERS
  // ==========================================
  Widget _buildGalleryHeader() {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        // File badge
        Container(
          padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
          decoration: BoxDecoration(
            color: const Color(0xFFECFDF5),
            borderRadius: BorderRadius.circular(8),
            border: Border.all(color: const Color(0xFFA7F3D0)),
          ),
          child: FittedBox(
            fit: BoxFit.scaleDown,
            child: Row(
              mainAxisSize: MainAxisSize.min,
              children: [
                const Icon(Icons.check_circle_outline_rounded,
                    size: 13, color: Color(0xFF059669)),
                const SizedBox(width: 5),
                Text(
                  '${_data.fileName} • اكتمل التحليل',
                  style: const TextStyle(
                    fontSize: 10,
                    fontWeight: FontWeight.bold,
                    color: Color(0xFF065F46),
                  ),
                ),
              ],
            ),
          ),
        ),

        const SizedBox(height: 8),

        const Text(
          'معرض الرسوم البيانية',
          style: TextStyle(
            fontSize: 20,
            fontWeight: FontWeight.w900,
            color: Color(0xFF0F172A),
          ),
        ),
        const SizedBox(height: 4),
        const Text(
          'مقارنة 18 نمطاً بصرياً لعرض البيانات واتخاذ القرارات الاستثمارية والتشغيلية',
          style: TextStyle(
            fontSize: 11,
            color: Color(0xFF64748B),
            height: 1.4,
          ),
        ),
      ],
    );
  }

  Widget _buildCategoryFilterBar() {
    return SingleChildScrollView(
      scrollDirection: Axis.horizontal,
      child: Row(
        children: [
          for (final cat in _categories) ...[
            GestureDetector(
              onTap: () => setState(() => _selectedCategory = cat['id']!),
              child: Container(
                margin: const EdgeInsets.only(left: 8),
                padding:
                    const EdgeInsets.symmetric(horizontal: 14, vertical: 7),
                decoration: BoxDecoration(
                  color: _selectedCategory == cat['id']
                      ? const Color(0xFF005B41)
                      : Colors.white,
                  borderRadius: BorderRadius.circular(20),
                  border: Border.all(
                    color: _selectedCategory == cat['id']
                        ? const Color(0xFF005B41)
                        : const Color(0xFFCBD5E1),
                  ),
                  boxShadow: _selectedCategory == cat['id']
                      ? [
                          BoxShadow(
                            color: const Color(0xFF005B41)
                                .withValues(alpha: 0.2),
                            blurRadius: 6,
                            offset: const Offset(0, 2),
                          ),
                        ]
                      : null,
                ),
                child: Text(
                  cat['label']!,
                  style: TextStyle(
                    fontSize: 12,
                    fontWeight: _selectedCategory == cat['id']
                        ? FontWeight.bold
                        : FontWeight.w500,
                    color: _selectedCategory == cat['id']
                        ? Colors.white
                        : const Color(0xFF475569),
                  ),
                ),
              ),
            ),
          ],
        ],
      ),
    );
  }

  // ==========================================
  // SHARED CHART CARD SHELL
  // ==========================================
  Widget _buildChartShell({
    required String numBadge,
    required String title,
    String? subtitle,
    Widget? actionWidget,
    required Widget child,
  }) {
    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(16),
        border: Border.all(color: const Color(0xFFE2E8F0)),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withValues(alpha: 0.02),
            blurRadius: 8,
            offset: const Offset(0, 2),
          ),
        ],
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          // Header Row
          Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      numBadge,
                      style: const TextStyle(
                        fontSize: 10,
                        fontWeight: FontWeight.bold,
                        color: Color(0xFF005B41),
                      ),
                    ),
                    const SizedBox(height: 2),
                    Text(
                      title,
                      style: const TextStyle(
                        fontSize: 14,
                        fontWeight: FontWeight.w800,
                        color: Color(0xFF0F172A),
                      ),
                    ),
                    if (subtitle != null) ...[
                      const SizedBox(height: 2),
                      Text(
                        subtitle,
                        style: const TextStyle(
                          fontSize: 10,
                          color: Color(0xFF64748B),
                        ),
                      ),
                    ],
                  ],
                ),
              ),
              ?actionWidget,
            ],
          ),

          const SizedBox(height: 12),
          child,
        ],
      ),
    );
  }

  // ==========================================
  // 18 SPECIALIZED CHART WIDGETS
  // ==========================================

  // 01. Line Chart
  Widget _buildChart01Line() {
    return _buildChartShell(
      numBadge: '01. رسم بياني خطي',
      title: 'اتجاه المبيعات عبر الأيام',
      actionWidget: Container(
        padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 3),
        decoration: BoxDecoration(
          color: const Color(0xFFD1FAE5),
          borderRadius: BorderRadius.circular(6),
        ),
        child: const Text(
          '+14.2%',
          style: TextStyle(
              fontSize: 10,
              fontWeight: FontWeight.bold,
              color: Color(0xFF065F46)),
        ),
      ),
      child: Column(
        children: [
          SizedBox(
            height: 130,
            width: double.infinity,
            child: CustomPaint(
              painter: LineChartPainter(
                normPoints: _data.linePoints,
                peakIdx: _data.peakIndex,
                peakTooltip: _data.peakTooltipText,
              ),
            ),
          ),
          const SizedBox(height: 8),
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: _data.lineXLabels
                .map((lbl) => Flexible(
                      child: Text(
                        lbl,
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                        style: const TextStyle(
                            fontSize: 9, color: Color(0xFF64748B)),
                      ),
                    ))
                .toList(),
          ),
        ],
      ),
    );
  }

  // 02. Area Chart
  Widget _buildChart02Area() {
    return _buildChartShell(
      numBadge: '02. رسم بياني مساحي',
      title: 'حجم المبيعات التراكمي عبر الزمن',
      subtitle: 'إجمالي الحجم: ${_data.areaTotalFormatted}',
      child: Column(
        children: [
          SizedBox(
            height: 120,
            width: double.infinity,
            child: CustomPaint(
              painter: AreaChartPainter(normPoints: _data.areaPoints),
            ),
          ),
          const SizedBox(height: 6),
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: _data.areaXLabels
                .map((lbl) => Text(lbl,
                    style: const TextStyle(
                        fontSize: 9, color: Color(0xFF64748B))))
                .toList(),
          ),
        ],
      ),
    );
  }

  // 03. Combined Chart
  Widget _buildChart03Combo() {
    return _buildChartShell(
      numBadge: '03. رسم بياني مدمج',
      title: 'المبيعات وهوامش الربح الشهري',
      actionWidget: Container(
        padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 3),
        decoration: BoxDecoration(
          color: const Color(0xFFECFDF5),
          borderRadius: BorderRadius.circular(6),
        ),
        child: Text(
          _data.comboMarginBadge,
          style: const TextStyle(
              fontSize: 10,
              fontWeight: FontWeight.bold,
              color: Color(0xFF065F46)),
        ),
      ),
      child: Column(
        children: [
          SizedBox(
            height: 130,
            width: double.infinity,
            child: CustomPaint(
              painter: CombinedChartPainter(
                barHeights: _data.comboBarHeights,
                margins: _data.comboMargins,
                badge: _data.comboMarginBadge,
              ),
            ),
          ),
          const SizedBox(height: 6),
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceAround,
            children: _data.comboLabels
                .map((lbl) => Text(lbl,
                    style: const TextStyle(
                        fontSize: 9, color: Color(0xFF64748B))))
                .toList(),
          ),
        ],
      ),
    );
  }

  // 04. Vertical Bar Chart
  Widget _buildChart04VerticalBar() {
    return _buildChartShell(
      numBadge: '04. أعمدة رأسية',
      title: 'مقارنة المبيعات حسب الفئة',
      subtitle: _data.categoriesSubtitle,
      child: Column(
        children: [
          SizedBox(
            height: 130,
            child: Row(
              crossAxisAlignment: CrossAxisAlignment.end,
              mainAxisAlignment: MainAxisAlignment.spaceEvenly,
              children: _data.topCategories.map((cat) {
                return Column(
                  mainAxisAlignment: MainAxisAlignment.end,
                  children: [
                    Text(
                      cat.value,
                      style: const TextStyle(
                          fontSize: 9,
                          fontWeight: FontWeight.bold,
                          color: Color(0xFF0F172A)),
                    ),
                    const SizedBox(height: 4),
                    Container(
                      width: 28,
                      height: 85 * cat.factor,
                      decoration: BoxDecoration(
                        color: cat.color,
                        borderRadius: BorderRadius.circular(4),
                      ),
                    ),
                    const SizedBox(height: 6),
                    Text(
                      cat.label,
                      style: const TextStyle(
                          fontSize: 9, color: Color(0xFF64748B)),
                    ),
                  ],
                );
              }).toList(),
            ),
          ),
        ],
      ),
    );
  }

  // 05. Horizontal Bar Chart (Best Sellers)
  Widget _buildChart05HorizontalBar() {
    return _buildChartShell(
      numBadge: '05. أعمدة أفقية',
      title: 'أفضل 5 منتجات مبيعاً',
      child: Column(
        children: _data.bestSellers.map((item) {
          return Padding(
            padding: const EdgeInsets.only(bottom: 10),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    Expanded(
                      child: Text(
                        item.name,
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                        style: const TextStyle(
                            fontSize: 11,
                            fontWeight: FontWeight.bold,
                            color: Color(0xFF0F172A)),
                      ),
                    ),
                    const SizedBox(width: 8),
                    Text(
                      item.amount,
                      style: const TextStyle(
                          fontSize: 11,
                          fontWeight: FontWeight.w800,
                          color: Color(0xFF005B41)),
                    ),
                  ],
                ),
                const SizedBox(height: 4),
                ClipRRect(
                  borderRadius: BorderRadius.circular(4),
                  child: LinearProgressIndicator(
                    value: item.ratio,
                    minHeight: 8,
                    backgroundColor: const Color(0xFFF1F5F9),
                    valueColor: AlwaysStoppedAnimation<Color>(item.color),
                  ),
                ),
              ],
            ),
          );
        }).toList(),
      ),
    );
  }

  // 06. Grouped Bar Chart
  Widget _buildChart06GroupedBar() {
    return _buildChartShell(
      numBadge: '06. أعمدة مجمعة',
      title: 'مقارنة الفترات (2023 مقابل 2024)',
      actionWidget: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          Container(
              width: 8, height: 8, color: const Color(0xFF005B41)),
          const SizedBox(width: 4),
          const Text('2024',
              style: TextStyle(fontSize: 10, color: Color(0xFF64748B))),
          const SizedBox(width: 8),
          Container(
              width: 8, height: 8, color: const Color(0xFFCBD5E1)),
          const SizedBox(width: 4),
          const Text('2023',
              style: TextStyle(fontSize: 10, color: Color(0xFF64748B))),
        ],
      ),
      child: SizedBox(
        height: 120,
        child: Row(
          crossAxisAlignment: CrossAxisAlignment.end,
          mainAxisAlignment: MainAxisAlignment.spaceEvenly,
          children: _data.groupedBranches.map((item) {
            return Column(
              mainAxisAlignment: MainAxisAlignment.end,
              children: [
                Row(
                  crossAxisAlignment: CrossAxisAlignment.end,
                  children: [
                    Container(
                      width: 14,
                      height: 80 * item.val1,
                      decoration: const BoxDecoration(
                        color: Color(0xFFCBD5E1),
                        borderRadius:
                            BorderRadius.vertical(top: Radius.circular(2)),
                      ),
                    ),
                    const SizedBox(width: 3),
                    Container(
                      width: 14,
                      height: 80 * item.val2,
                      decoration: const BoxDecoration(
                        color: Color(0xFF005B41),
                        borderRadius:
                            BorderRadius.vertical(top: Radius.circular(2)),
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 6),
                Text(
                  item.label,
                  style:
                      const TextStyle(fontSize: 9, color: Color(0xFF64748B)),
                ),
              ],
            );
          }).toList(),
        ),
      ),
    );
  }

  // 07. Stacked Bar Chart
  Widget _buildChart07StackedBar() {
    return _buildChartShell(
      numBadge: '07. أعمدة مكدسة',
      title: 'مكونات المبيعات حسب الربع السنوي',
      child: SizedBox(
        height: 120,
        child: Row(
          crossAxisAlignment: CrossAxisAlignment.end,
          mainAxisAlignment: MainAxisAlignment.spaceEvenly,
          children: _data.stackedPeriods.map((item) {
            final totalH = 80 * item.totalHeightFactor;
            return Column(
              mainAxisAlignment: MainAxisAlignment.end,
              children: [
                Container(
                  width: 22,
                  height: totalH,
                  decoration: BoxDecoration(
                    borderRadius: BorderRadius.circular(3),
                  ),
                  clipBehavior: Clip.antiAlias,
                  child: Column(
                    children: [
                      Expanded(
                          flex: (item.r1 * 100).round(),
                          child: Container(color: const Color(0xFF64748B))),
                      Expanded(
                          flex: (item.r2 * 100).round(),
                          child: Container(color: const Color(0xFF0D9488))),
                      Expanded(
                          flex: (item.r3 * 100).round(),
                          child: Container(color: const Color(0xFF005B41))),
                    ],
                  ),
                ),
                const SizedBox(height: 6),
                Text(
                  item.label,
                  style:
                      const TextStyle(fontSize: 9, color: Color(0xFF64748B)),
                ),
              ],
            );
          }).toList(),
        ),
      ),
    );
  }

  // 08. 100% Stacked Bar
  Widget _buildChart08Stacked100() {
    return _buildChartShell(
      numBadge: '08. مكدس نسبي 100%',
      title: 'نسب الحصة لفئات المنتجات',
      child: Column(
        children: _data.stacked100Rows.map((row) {
          return Padding(
            padding: const EdgeInsets.only(bottom: 8),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    Text(row.period,
                        style: const TextStyle(
                            fontSize: 10,
                            fontWeight: FontWeight.bold,
                            color: Color(0xFF0F172A))),
                    const SizedBox(width: 8),
                    Expanded(
                      child: Text(
                        row.caption,
                        textAlign: TextAlign.end,
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                        style: const TextStyle(
                            fontSize: 9, color: Color(0xFF64748B)),
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 4),
                ClipRRect(
                  borderRadius: BorderRadius.circular(4),
                  child: SizedBox(
                    height: 12,
                    child: Row(
                      children: [
                        Expanded(
                            flex: row.w1,
                            child: Container(color: const Color(0xFF64748B))),
                        Expanded(
                            flex: row.w2,
                            child: Container(color: const Color(0xFF0D9488))),
                        Expanded(
                            flex: row.w3,
                            child: Container(color: const Color(0xFF005B41))),
                      ],
                    ),
                  ),
                ),
              ],
            ),
          );
        }).toList(),
      ),
    );
  }

  // 09. Donut Chart
  Widget _buildChart09Donut() {
    return _buildChartShell(
      numBadge: '09. رسم بياني حلقي',
      title: 'توزيع المبيعات حسب طريقة الدفع',
      child: Row(
        children: [
          // Donut circle
          SizedBox(
            width: 100,
            height: 100,
            child: Stack(
              alignment: Alignment.center,
              children: [
                CustomPaint(
                  size: const Size(100, 100),
                  painter:
                      DonutChartPainter(segments: _data.donutSegments),
                ),
                Column(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    Text(
                      _data.donutTotalFormatted,
                      style: const TextStyle(
                        fontSize: 12,
                        fontWeight: FontWeight.w900,
                        color: Color(0xFF0F172A),
                      ),
                    ),
                    const Text(
                      'الإجمالي',
                      style: TextStyle(
                        fontSize: 8,
                        color: Color(0xFF64748B),
                      ),
                    ),
                  ],
                ),
              ],
            ),
          ),
          const SizedBox(width: 16),

          // Legend items
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: _data.donutSegments.map((seg) {
                return Padding(
                  padding: const EdgeInsets.only(bottom: 4),
                  child: Row(
                    children: [
                      Container(
                        width: 8,
                        height: 8,
                        decoration: BoxDecoration(
                          color: seg.color,
                          shape: BoxShape.circle,
                        ),
                      ),
                      const SizedBox(width: 6),
                      Expanded(
                        child: Text(
                          seg.label,
                          maxLines: 1,
                          overflow: TextOverflow.ellipsis,
                          style: const TextStyle(
                              fontSize: 10, color: Color(0xFF334155)),
                        ),
                      ),
                      const SizedBox(width: 4),
                      Text(
                        '${(seg.pct * 100).toStringAsFixed(0)}%',
                        style: const TextStyle(
                          fontSize: 10,
                          fontWeight: FontWeight.bold,
                          color: Color(0xFF0F172A),
                        ),
                      ),
                    ],
                  ),
                );
              }).toList(),
            ),
          ),
        ],
      ),
    );
  }

  // 10. Pie Chart
  Widget _buildChart10Pie() {
    return _buildChartShell(
      numBadge: '10. رسم بياني دائري',
      title: 'نسب المبيعات حسب الفئات',
      subtitle: _data.pieSubtitle,
      child: Row(
        children: [
          SizedBox(
            width: 90,
            height: 90,
            child: CustomPaint(
              size: const Size(90, 90),
              painter: PieChartPainter(segments: _data.pieSegments),
            ),
          ),
          const SizedBox(width: 16),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: _data.pieSegments.map((slice) {
                return Padding(
                  padding: const EdgeInsets.only(bottom: 6),
                  child: Row(
                    children: [
                      Container(
                        width: 10,
                        height: 10,
                        decoration: BoxDecoration(
                          color: slice.color,
                          borderRadius: BorderRadius.circular(2),
                        ),
                      ),
                      const SizedBox(width: 6),
                      Expanded(
                        child: Text(
                          slice.label,
                          maxLines: 1,
                          overflow: TextOverflow.ellipsis,
                          style: const TextStyle(
                              fontSize: 10, color: Color(0xFF334155)),
                        ),
                      ),
                      const SizedBox(width: 4),
                      Text(
                        '${(slice.pct * 100).toStringAsFixed(0)}%',
                        style: const TextStyle(
                          fontSize: 10,
                          fontWeight: FontWeight.bold,
                          color: Color(0xFF0F172A),
                        ),
                      ),
                    ],
                  ),
                );
              }).toList(),
            ),
          ),
        ],
      ),
    );
  }

  // 11. Treemap
  Widget _buildChart11Treemap() {
    return _buildChartShell(
      numBadge: '11. خريطة شجرة',
      title: 'مساهمة الفئات في إجمالي المبيعات',
      child: SizedBox(
        height: 120,
        child: Row(
          children: [
            // Left large block
            Expanded(
              flex: 55,
              child: Container(
                padding: const EdgeInsets.all(8),
                decoration: BoxDecoration(
                  color: const Color(0xFF005B41),
                  borderRadius: BorderRadius.circular(6),
                ),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(_data.treemap.block1Title,
                        style: const TextStyle(
                            color: Colors.white,
                            fontSize: 11,
                            fontWeight: FontWeight.bold)),
                    const SizedBox(height: 2),
                    Text(_data.treemap.block1Amount,
                        style: const TextStyle(
                            color: Colors.white,
                            fontSize: 13,
                            fontWeight: FontWeight.w900)),
                    const Spacer(),
                    Text(_data.treemap.block1Subtitle,
                        style: const TextStyle(
                            color: Colors.white70, fontSize: 9)),
                  ],
                ),
              ),
            ),
            const SizedBox(width: 6),

            // Right column split
            Expanded(
              flex: 45,
              child: Column(
                children: [
                  Expanded(
                    child: Container(
                      width: double.infinity,
                      padding: const EdgeInsets.all(6),
                      decoration: BoxDecoration(
                        color: const Color(0xFF0D9488),
                        borderRadius: BorderRadius.circular(6),
                      ),
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(_data.treemap.block2Title,
                              style: const TextStyle(
                                  color: Colors.white,
                                  fontSize: 10,
                                  fontWeight: FontWeight.bold)),
                          Text(_data.treemap.block2Amount,
                              style: const TextStyle(
                                  color: Colors.white,
                                  fontSize: 11,
                                  fontWeight: FontWeight.w800)),
                        ],
                      ),
                    ),
                  ),
                  const SizedBox(height: 4),
                  Expanded(
                    child: Row(
                      children: [
                        Expanded(
                          child: Container(
                            padding: const EdgeInsets.all(4),
                            decoration: BoxDecoration(
                              color: const Color(0xFF334155),
                              borderRadius: BorderRadius.circular(6),
                            ),
                            child: Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                Text(_data.treemap.block3Title,
                                    style: const TextStyle(
                                        color: Colors.white,
                                        fontSize: 8,
                                        fontWeight: FontWeight.bold)),
                                Text(_data.treemap.block3Amount,
                                    style: const TextStyle(
                                        color: Colors.white, fontSize: 9)),
                              ],
                            ),
                          ),
                        ),
                        const SizedBox(width: 4),
                        Expanded(
                          child: Container(
                            padding: const EdgeInsets.all(4),
                            decoration: BoxDecoration(
                              color: const Color(0xFF64748B),
                              borderRadius: BorderRadius.circular(6),
                            ),
                            child: Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                Text(_data.treemap.block4Title,
                                    style: const TextStyle(
                                        color: Colors.white,
                                        fontSize: 8,
                                        fontWeight: FontWeight.bold)),
                                Text(_data.treemap.block4Amount,
                                    style: const TextStyle(
                                        color: Colors.white, fontSize: 9)),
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

  // 12. Waterfall Chart
  Widget _buildChart12Waterfall() {
    return _buildChartShell(
      numBadge: '12. مخطط الشلال',
      title: 'مساهمة إلى مجمل الربح',
      subtitle: 'صافي الربح المحقق: ${_data.waterfallNetFormatted}',
      child: SizedBox(
        height: 120,
        child: Row(
          crossAxisAlignment: CrossAxisAlignment.end,
          mainAxisAlignment: MainAxisAlignment.spaceEvenly,
          children: [
            // Revenue (Green)
            _buildWaterfallColumn(
              label: 'الإيراد',
              amount: _data.revenueStr,
              height: 70,
              color: const Color(0xFF005B41),
            ),
            // COGS (Red negative)
            _buildWaterfallColumn(
              label: 'التكلفة',
              amount: _data.cogsStr,
              height: 42,
              color: const Color(0xFFDC2626),
              offsetY: 28,
            ),
            // Discounts (Red)
            _buildWaterfallColumn(
              label: 'المصاريف',
              amount: _data.discountsStr,
              height: 22,
              color: const Color(0xFFDC2626),
              offsetY: 20,
            ),
            // Net Gross Profit (Teal)
            _buildWaterfallColumn(
              label: 'مجمل الربح',
              amount: _data.grossProfitStr,
              height: 35,
              color: const Color(0xFF0D9488),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildWaterfallColumn({
    required String label,
    required String amount,
    required double height,
    required Color color,
    double offsetY = 0,
  }) {
    return Column(
      mainAxisAlignment: MainAxisAlignment.end,
      children: [
        Text(amount,
            style: const TextStyle(
                fontSize: 8,
                fontWeight: FontWeight.bold,
                color: Color(0xFF0F172A))),
        const SizedBox(height: 3),
        Container(
          margin: EdgeInsets.only(bottom: offsetY),
          width: 24,
          height: height,
          decoration: BoxDecoration(
            color: color,
            borderRadius: BorderRadius.circular(3),
          ),
        ),
        const SizedBox(height: 4),
        Text(label,
            style:
                const TextStyle(fontSize: 8, color: Color(0xFF64748B))),
      ],
    );
  }

  // 13. Scatter Plot
  Widget _buildChart13Scatter() {
    return _buildChartShell(
      numBadge: '13. مخطط الانتشار',
      title: 'علاقة السعر بعدد الوحدات المباعة',
      subtitle: _data.scatterRelationLabel,
      child: Column(
        children: [
          SizedBox(
            height: 110,
            width: double.infinity,
            child: CustomPaint(
              painter: ScatterPlotPainter(points: _data.scatterPoints),
            ),
          ),
          const SizedBox(height: 4),
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Flexible(
                child: Text(_data.scatterBottomRight,
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    style: const TextStyle(
                        fontSize: 8, color: Color(0xFF64748B))),
              ),
              const SizedBox(width: 4),
              Flexible(
                child: Text(_data.scatterBottomLeft,
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    style: const TextStyle(
                        fontSize: 8, color: Color(0xFF64748B))),
              ),
            ],
          ),
        ],
      ),
    );
  }

  // 14. Histogram
  Widget _buildChart14Histogram() {
    return _buildChartShell(
      numBadge: '14. المدرج التكراري',
      title: 'توزيع قيم الفواتير الشرائية',
      subtitle: _data.histogramCountLabel,
      child: SizedBox(
        height: 110,
        child: Row(
          crossAxisAlignment: CrossAxisAlignment.end,
          mainAxisAlignment: MainAxisAlignment.spaceEvenly,
          children: _data.histogramBins.map((bin) {
            return Column(
              mainAxisAlignment: MainAxisAlignment.end,
              children: [
                Text(bin.count,
                    style: const TextStyle(
                        fontSize: 8,
                        fontWeight: FontWeight.bold,
                        color: Color(0xFF0F172A))),
                const SizedBox(height: 2),
                Container(
                  width: 32,
                  height: (48 * bin.height).clamp(6.0, 50.0),
                  decoration: BoxDecoration(
                    color: bin.isPeak
                        ? const Color(0xFF005B41)
                        : const Color(0xFF0D9488).withValues(alpha: 0.6),
                    borderRadius:
                        const BorderRadius.vertical(top: Radius.circular(3)),
                  ),
                ),
                const SizedBox(height: 4),
                Text(bin.label,
                    style: const TextStyle(
                        fontSize: 8, color: Color(0xFF64748B))),
              ],
            );
          }).toList(),
        ),
      ),
    );
  }

  // 15. Box Plot
  Widget _buildChart15BoxPlot() {
    return _buildChartShell(
      numBadge: '15. الصندوق والطرفين',
      title: 'توزيع الأسعار وانكشاف القنوات',
      child: Column(
        children: [
          // Box 1
          Row(
            children: [
              SizedBox(
                width: 90,
                child: Text(_data.boxPlot1.title,
                    style: const TextStyle(
                        fontSize: 9,
                        fontWeight: FontWeight.bold,
                        color: Color(0xFF0F172A))),
              ),
              Expanded(
                child: SizedBox(
                  height: 36,
                  child: CustomPaint(
                    painter: BoxPlotPainter(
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
              ),
            ],
          ),
          const SizedBox(height: 8),

          // Box 2
          Row(
            children: [
              SizedBox(
                width: 90,
                child: Text(_data.boxPlot2.title,
                    style: const TextStyle(
                        fontSize: 9,
                        fontWeight: FontWeight.bold,
                        color: Color(0xFF0F172A))),
              ),
              Expanded(
                child: SizedBox(
                  height: 36,
                  child: CustomPaint(
                    painter: BoxPlotPainter(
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
              ),
            ],
          ),
        ],
      ),
    );
  }

  // 16. Heatmap
  Widget _buildChart16Heatmap() {
    return _buildChartShell(
      numBadge: '16. الخريطة الحرارية',
      title: 'خريطة المبيعات بحسب اليوم والساعة',
      child: Column(
        children: [
          for (final day in _data.heatmapDays) ...[
            Padding(
              padding: const EdgeInsets.only(bottom: 4),
              child: Row(
                children: [
                  SizedBox(
                    width: 44,
                    child: Text(
                      day.day,
                      style: TextStyle(
                        fontSize: 9,
                        fontWeight: day.isPeakDay
                            ? FontWeight.bold
                            : FontWeight.normal,
                        color: day.isPeakDay
                            ? const Color(0xFF005B41)
                            : const Color(0xFF64748B),
                      ),
                    ),
                  ),
                  for (final val in day.values) ...[
                    Expanded(
                      child: Container(
                        height: 18,
                        margin: const EdgeInsets.symmetric(horizontal: 2),
                        decoration: BoxDecoration(
                          color: const Color(0xFF005B41)
                              .withValues(alpha: val.clamp(0.12, 1.0)),
                          borderRadius: BorderRadius.circular(2),
                        ),
                      ),
                    ),
                  ],
                ],
              ),
            ),
          ],
        ],
      ),
    );
  }

  // 17. Pareto Chart
  Widget _buildChart17Pareto() {
    return _buildChartShell(
      numBadge: '17. مخطط باريتو (80/20)',
      title: 'المخزون الأكثر مساهمة في المبيعات',
      actionWidget: Container(
        padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 3),
        decoration: BoxDecoration(
          color: const Color(0xFFECFDF5),
          borderRadius: BorderRadius.circular(6),
        ),
        child: const Text(
          'قاعدة 80/20',
          style: TextStyle(
              fontSize: 9,
              fontWeight: FontWeight.bold,
              color: Color(0xFF065F46)),
        ),
      ),
      child: Column(
        children: [
          SizedBox(
            height: 110,
            width: double.infinity,
            child: CustomPaint(
              painter: ParetoChartPainter(items: _data.paretoItems),
            ),
          ),
          const SizedBox(height: 6),
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceAround,
            children: _data.paretoItems
                .map((it) => Flexible(
                      child: Text(
                        it.label,
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                        style: const TextStyle(
                            fontSize: 8, color: Color(0xFF64748B)),
                      ),
                    ))
                .toList(),
          ),
        ],
      ),
    );
  }

  // 18. Bullet Chart
  Widget _buildChart18Bullet() {
    return _buildChartShell(
      numBadge: '18. المؤشر النقطي (Bullet)',
      title: 'مخطط المؤشر النقطي مقابل الهدف',
      child: Column(
        children: [
          _buildSingleBulletItem(_data.bullet1),
          const SizedBox(height: 10),
          _buildSingleBulletItem(_data.bullet2),
        ],
      ),
    );
  }

  Widget _buildSingleBulletItem(BulletMetricItem item) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Row(
          mainAxisAlignment: MainAxisAlignment.spaceBetween,
          children: [
            Expanded(
              child: Text(
                item.title,
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
                style: const TextStyle(
                    fontSize: 10,
                    fontWeight: FontWeight.bold,
                    color: Color(0xFF0F172A)),
              ),
            ),
            const SizedBox(width: 6),
            Text(item.ratioStr,
                style: const TextStyle(
                    fontSize: 9,
                    fontWeight: FontWeight.bold,
                    color: Color(0xFF005B41))),
          ],
        ),
        const SizedBox(height: 4),
        Stack(
          alignment: Alignment.centerLeft,
          children: [
            // Background grey range
            Container(
              height: 14,
              decoration: BoxDecoration(
                color: const Color(0xFFE2E8F0),
                borderRadius: BorderRadius.circular(3),
              ),
            ),
            // Actual progress bar
            FractionallySizedBox(
              widthFactor: item.actualWidthFactor.clamp(0.0, 1.0),
              child: Container(
                height: 8,
                decoration: BoxDecoration(
                  color: item.barColor,
                  borderRadius: BorderRadius.circular(2),
                ),
              ),
            ),
            // Target marker line
            Positioned(
              left: (item.targetMarkerFactor * 260).clamp(10.0, 250.0),
              child: Container(
                width: 3,
                height: 18,
                color: const Color(0xFFDC2626),
              ),
            ),
          ],
        ),
        const SizedBox(height: 2),
        Text(item.targetLabel,
            style:
                const TextStyle(fontSize: 8, color: Color(0xFF64748B))),
      ],
    );
  }

  // ==========================================
  // BOTTOM ENGINE BANNER
  // ==========================================
  Widget _buildEngineBanner() {
    return Container(
      padding: const EdgeInsets.all(14),
      decoration: BoxDecoration(
        color: const Color(0xFF0F172A),
        borderRadius: BorderRadius.circular(14),
      ),
      child: const Row(
        children: [
          StockMindLogoIcon(size: 32, borderRadius: 8),
          SizedBox(width: 12),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  'محرك الرسوم والتصور التفاعلي StockMind Engine',
                  style: TextStyle(
                    fontSize: 11,
                    fontWeight: FontWeight.bold,
                    color: Colors.white,
                  ),
                ),
                SizedBox(height: 2),
                Text(
                  'يدعم 18 نمطاً بيانياً متقدماً لعرض وتحليل البيانات المالية والتشغيلية',
                  style: TextStyle(
                    fontSize: 9,
                    color: Color(0xFF94A3B8),
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  // ==========================================
  // BOTTOM NAVIGATION BAR
  // ==========================================
  Widget _buildBottomNavigationBar() {
    final navItems = [
      {'title': 'التحليل', 'icon': Icons.insights_rounded},
      {'title': 'المبيعات', 'icon': Icons.point_of_sale_rounded},
      {'title': 'المخزون', 'icon': Icons.storefront_rounded},
      {'title': 'التنبيهات', 'icon': Icons.notifications_none_rounded},
      {'title': 'المزيد', 'icon': Icons.tune_rounded},
    ];

    return Container(
      decoration: const BoxDecoration(
        color: Colors.white,
        border: Border(
          top: BorderSide(color: Color(0xFFE2E8F0), width: 1),
        ),
      ),
      padding: const EdgeInsets.symmetric(vertical: 6),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceAround,
        children: [
          for (int i = 0; i < navItems.length; i++) ...[
            Expanded(
              child: GestureDetector(
                onTap: () {
                  setState(() => _navIndex = i);
                  widget.onNavTabChanged?.call(i);
                },
                behavior: HitTestBehavior.opaque,
                child: Column(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    Icon(
                      navItems[i]['icon'] as IconData,
                      size: 22,
                      color: _navIndex == i
                          ? const Color(0xFF005B41)
                          : const Color(0xFF94A3B8),
                    ),
                    const SizedBox(height: 3),
                    Text(
                      navItems[i]['title'] as String,
                      style: TextStyle(
                        fontSize: 11,
                        fontWeight:
                            _navIndex == i ? FontWeight.bold : FontWeight.w500,
                        color: _navIndex == i
                            ? const Color(0xFF005B41)
                            : const Color(0xFF64748B),
                      ),
                    ),
                  ],
                ),
              ),
            ),
          ],
        ],
      ),
    );
  }
}
