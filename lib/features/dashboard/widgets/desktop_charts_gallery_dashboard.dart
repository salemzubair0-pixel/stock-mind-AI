import 'package:flutter/material.dart';
import '../../../core/models/analysis_result_model.dart';
import '../../analysis/models/dashboard_chart_data.dart';
import '../../analysis/widgets/stockmind_logo_icon.dart';
import 'dashboard_chart_painters.dart';

/// Desktop Dashboard 2: معرض الرسوم البيانية (Desktop Charts Gallery - 18 Visual Models in Groups A, B, C, D, E)
/// Matches Image 4 precisely.
class DesktopChartsGalleryDashboard extends StatefulWidget {
  final AnalysisResultModel? result;
  final DashboardChartData? chartData;
  final String activeNavId;
  final ValueChanged<String>? onNavChanged;
  final VoidCallback? onUploadNewFile;
  final VoidCallback? onExportPdf;

  const DesktopChartsGalleryDashboard({
    super.key,
    this.result,
    this.chartData,
    this.activeNavId = 'charts-gallery',
    this.onNavChanged,
    this.onUploadNewFile,
    this.onExportPdf,
  });

  @override
  State<DesktopChartsGalleryDashboard> createState() =>
      _DesktopChartsGalleryDashboardState();
}

class _DesktopChartsGalleryDashboardState
    extends State<DesktopChartsGalleryDashboard> {
  late DashboardChartData _data;
  String _activeFilter = 'all';
  final ScrollController _scrollController = ScrollController();
  final TextEditingController _searchController = TextEditingController();

  final List<Map<String, String>> _filterPills = const [
    {'id': 'all', 'label': 'الكل (18)'},
    {'id': 'time', 'label': 'الرسوم الزمنية (3)'},
    {'id': 'compare', 'label': 'المقارنة والترتيب (4)'},
    {'id': 'share', 'label': 'التوزيع والمساهمة (4)'},
    {'id': 'rel', 'label': 'العلاقات والتوزيعات (4)'},
    {'id': 'advanced', 'label': 'التحليلات المتقدمة (2)'},
  ];

  @override
  void initState() {
    super.initState();
    _data = widget.chartData ?? DashboardChartData.fromResult(widget.result);
  }

  @override
  void didUpdateWidget(covariant DesktopChartsGalleryDashboard oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (widget.chartData != null) {
      _data = widget.chartData!;
    } else if (oldWidget.result != widget.result) {
      _data = DashboardChartData.fromResult(widget.result);
    }
  }

  @override
  void dispose() {
    _scrollController.dispose();
    _searchController.dispose();
    super.dispose();
  }

  bool _isGroupVisible(String groupId) {
    if (_activeFilter == 'all') return true;
    return _activeFilter == groupId;
  }

  @override
  Widget build(BuildContext context) {
    return Directionality(
      textDirection: TextDirection.rtl,
      child: Scaffold(
        backgroundColor: const Color(0xFFF8FAFC),
        body: Row(
          children: [
            // 1. Fixed Right Sidebar (280px)
            _buildSidebar(),

            // 2. Main Content Area
            Expanded(
              child: Column(
                children: [
                  // Top Header with Search and Export PDF
                  _buildTopNavbar(),

                  // Scrollable Gallery Body
                  Expanded(
                    child: SingleChildScrollView(
                      controller: _scrollController,
                      padding: const EdgeInsets.symmetric(
                        horizontal: 32,
                        vertical: 24,
                      ),
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.stretch,
                        children: [
                          // Gallery Header with Title & Filter Pills
                          _buildGalleryHeader(),
                          const SizedBox(height: 24),

                          // GROUP A: TIME-SERIES (3 cards)
                          if (_isGroupVisible('time')) ...[
                            _buildGroupSectionHeader(
                              groupLetter: 'المجموعة أ',
                              title: 'الرسوم الزمنية (Time-Series)',
                              badge: '3 نماذج معيارية',
                            ),
                            const SizedBox(height: 14),
                            _buildGroupARow(),
                            const SizedBox(height: 28),
                          ],

                          // GROUP B: COMPARISON & RANKING (4 cards)
                          if (_isGroupVisible('compare')) ...[
                            _buildGroupSectionHeader(
                              groupLetter: 'المجموعة ب',
                              title: 'المقارنة والترتيب (Category Comparison)',
                              badge: '4 نماذج معيارية',
                            ),
                            const SizedBox(height: 14),
                            _buildGroupBGrid(),
                            const SizedBox(height: 28),
                          ],

                          // GROUP C: COMPOSITION & CONTRIBUTION (4 cards)
                          if (_isGroupVisible('share')) ...[
                            _buildGroupSectionHeader(
                              groupLetter: 'المجموعة ج',
                              title:
                                  'التوزيع والمساهمة (Composition & Contribution)',
                              badge: '4 نماذج معيارية',
                            ),
                            const SizedBox(height: 14),
                            _buildGroupCGrid(),
                            const SizedBox(height: 28),
                          ],

                          // GROUP D: RELATIONSHIP & DISTRIBUTION (4 cards)
                          if (_isGroupVisible('rel')) ...[
                            _buildGroupSectionHeader(
                              groupLetter: 'المجموعة د',
                              title:
                                  'العلاقات والتوزيعات (Relationship & Distribution)',
                              badge: '4 نماذج معيارية',
                            ),
                            const SizedBox(height: 14),
                            _buildGroupDGrid(),
                            const SizedBox(height: 28),
                          ],

                          // GROUP E: ADVANCED ANALYTICS (2 cards)
                          if (_isGroupVisible('advanced')) ...[
                            _buildGroupSectionHeader(
                              groupLetter: 'المجموعة هـ',
                              title: 'التحليلات المتقدمة (Advanced Analytics)',
                              badge: '2 نماذج متقدمة',
                            ),
                            const SizedBox(height: 14),
                            _buildGroupERow(),
                            const SizedBox(height: 28),
                          ],

                          // Bottom Engine Banner
                          _buildEngineBanner(),
                          const SizedBox(height: 32),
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
    );
  }

  // ==========================================
  // SIDEBAR
  // ==========================================
  Widget _buildSidebar() {
    final navItems = [
      {
        'id': 'analytics-dashboard',
        'title': 'لوحة التحليل',
        'icon': Icons.insights_rounded,
        'isEnabled': true,
      },
      {
        'id': 'charts-gallery',
        'title': 'معرض الرسوم البيانية',
        'icon': Icons.auto_awesome_mosaic_rounded,
        'isEnabled': true,
      },
      {
        'id': 'sales-analysis',
        'title': 'تحليل المبيعات',
        'icon': Icons.point_of_sale_rounded,
        'isEnabled': false,
      },
      {
        'id': 'products-categories',
        'title': 'المنتجات والفئات',
        'icon': Icons.category_rounded,
        'isEnabled': false,
      },
      {
        'id': 'inventory-analysis',
        'title': 'تحليل المخزون',
        'icon': Icons.storefront_rounded,
        'isEnabled': false,
      },
      {
        'id': 'alerts-recommendations',
        'title': 'التنبيهات والتوصيات',
        'icon': Icons.notifications_none_rounded,
        'isEnabled': false,
      },
      {
        'id': 'data-quality',
        'title': 'جودة البيانات',
        'icon': Icons.verified_user_outlined,
        'isEnabled': false,
      },
      {
        'id': 'analysis-history',
        'title': 'سجل التحليلات',
        'icon': Icons.history_rounded,
        'isEnabled': false,
      },
    ];

    return Container(
      width: 280,
      decoration: const BoxDecoration(
        color: Colors.white,
        border: Border(
          left: BorderSide(color: Color(0xFFE2E8F0), width: 1),
        ),
      ),
      child: Column(
        children: [
          Container(
            height: 72,
            padding: const EdgeInsets.symmetric(horizontal: 20),
            decoration: const BoxDecoration(
              border: Border(
                bottom: BorderSide(color: Color(0xFFEFF4FF), width: 1),
              ),
            ),
            child: const Row(
              children: [
                StockMindLogoIcon(size: 38, borderRadius: 10),
                SizedBox(width: 12),
                Expanded(
                  child: Column(
                    mainAxisAlignment: MainAxisAlignment.center,
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        'StockMind AI',
                        overflow: TextOverflow.ellipsis,
                        style: TextStyle(
                          fontSize: 16,
                          fontWeight: FontWeight.w900,
                          color: Color(0xFF005B41),
                          height: 1.1,
                        ),
                      ),
                      SizedBox(height: 3),
                      Text(
                        'منصة التحليلات الذكية',
                        overflow: TextOverflow.ellipsis,
                        style: TextStyle(
                          fontSize: 10,
                          color: Color(0xFF64748B),
                          fontWeight: FontWeight.w500,
                        ),
                      ),
                    ],
                  ),
                ),
              ],
            ),
          ),
          Expanded(
            child: ListView(
              padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 16),
              children: [
                for (final item in navItems) ...[
                  _buildSidebarItem(
                    id: item['id'] as String,
                    title: item['title'] as String,
                    icon: item['icon'] as IconData,
                    isActive: widget.activeNavId == item['id'],
                    isEnabled: item['isEnabled'] as bool,
                  ),
                ],
              ],
            ),
          ),
          Container(
            padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 14),
            decoration: const BoxDecoration(
              border: Border(
                top: BorderSide(color: Color(0xFFEFF4FF), width: 1),
              ),
            ),
            child: const Row(
              children: [
                Icon(Icons.settings_outlined,
                    size: 18, color: Color(0xFF64748B)),
                SizedBox(width: 10),
                Text(
                  'الإعدادات',
                  style: TextStyle(
                    fontSize: 12,
                    fontWeight: FontWeight.w600,
                    color: Color(0xFF475569),
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildSidebarItem({
    required String id,
    required String title,
    required IconData icon,
    required bool isActive,
    bool isEnabled = true,
  }) {
    if (!isEnabled) {
      return Padding(
        padding: const EdgeInsets.only(bottom: 4),
        child: Container(
          padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 10),
          decoration: BoxDecoration(
            color: Colors.transparent,
            borderRadius: BorderRadius.circular(10),
          ),
          child: Row(
            children: [
              Icon(
                icon,
                size: 20,
                color: const Color(0xFFCBD5E1),
              ),
              const SizedBox(width: 12),
              Expanded(
                child: Text(
                  title,
                  style: const TextStyle(
                    fontSize: 13,
                    fontWeight: FontWeight.w500,
                    color: Color(0xFF94A3B8),
                  ),
                ),
              ),
              Container(
                padding: const EdgeInsets.symmetric(horizontal: 7, vertical: 2),
                decoration: BoxDecoration(
                  color: const Color(0xFFF1F5F9),
                  borderRadius: BorderRadius.circular(6),
                  border: Border.all(color: const Color(0xFFE2E8F0)),
                ),
                child: const Text(
                  'قريباً',
                  style: TextStyle(
                    fontSize: 10,
                    fontWeight: FontWeight.w600,
                    color: Color(0xFF94A3B8),
                  ),
                ),
              ),
            ],
          ),
        ),
      );
    }

    return Padding(
      padding: const EdgeInsets.only(bottom: 4),
      child: Material(
        color: Colors.transparent,
        child: InkWell(
          onTap: () => widget.onNavChanged?.call(id),
          borderRadius: BorderRadius.circular(10),
          child: Container(
            padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 11),
            decoration: BoxDecoration(
              color: isActive ? const Color(0xFF005B41) : Colors.transparent,
              borderRadius: BorderRadius.circular(10),
              boxShadow: isActive
                  ? [
                      BoxShadow(
                        color: const Color(0xFF005B41).withValues(alpha: 0.2),
                        blurRadius: 8,
                        offset: const Offset(0, 2),
                      ),
                    ]
                  : null,
            ),
            child: Row(
              children: [
                Icon(
                  icon,
                  size: 20,
                  color: isActive ? Colors.white : const Color(0xFF475569),
                ),
                const SizedBox(width: 12),
                Expanded(
                  child: Text(
                    title,
                    style: TextStyle(
                      fontSize: 13,
                      fontWeight: isActive ? FontWeight.w800 : FontWeight.w600,
                      color: isActive ? Colors.white : const Color(0xFF1E293B),
                    ),
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }

  // ==========================================
  // TOP NAVBAR
  // ==========================================
  Widget _buildTopNavbar() {
    return Container(
      height: 64,
      padding: const EdgeInsets.symmetric(horizontal: 32),
      decoration: const BoxDecoration(
        color: Colors.white,
        border: Border(
          bottom: BorderSide(color: Color(0xFFE2E8F0), width: 1),
        ),
      ),
      child: Row(
        children: [
          // Search Input
          Container(
            width: 320,
            height: 38,
            decoration: BoxDecoration(
              color: const Color(0xFFF8FAFC),
              borderRadius: BorderRadius.circular(8),
              border: Border.all(color: const Color(0xFFE2E8F0)),
            ),
            padding: const EdgeInsets.symmetric(horizontal: 12),
            child: Row(
              children: [
                const Icon(Icons.search_rounded,
                    size: 18, color: Color(0xFF94A3B8)),
                const SizedBox(width: 8),
                Expanded(
                  child: TextField(
                    controller: _searchController,
                    decoration: const InputDecoration(
                      hintText: 'ابحث في الرسوم البيانية أو التقارير...',
                      hintStyle:
                          TextStyle(fontSize: 11, color: Color(0xFF94A3B8)),
                      border: InputBorder.none,
                      isDense: true,
                    ),
                    style: const TextStyle(fontSize: 12),
                  ),
                ),
              ],
            ),
          ),

          const SizedBox(width: 16),

          // Engine badge
          Container(
            padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 5),
            decoration: BoxDecoration(
              color: const Color(0xFFEFF6FF),
              borderRadius: BorderRadius.circular(6),
              border: Border.all(color: const Color(0xFFDBEAFE)),
            ),
            child: const Row(
              children: [
                Icon(Icons.auto_awesome, size: 14, color: Color(0xFF2563EB)),
                SizedBox(width: 6),
                Text(
                  'محرك الرسوم التفاعلية 18 لوحة',
                  style: TextStyle(
                    fontSize: 11,
                    fontWeight: FontWeight.bold,
                    color: Color(0xFF1D4ED8),
                  ),
                ),
              ],
            ),
          ),

          const Spacer(),

          // Export PDF Button
          ElevatedButton.icon(
            onPressed: widget.onExportPdf,
            style: ElevatedButton.styleFrom(
              backgroundColor: const Color(0xFF005B41),
              foregroundColor: Colors.white,
              padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 10),
              elevation: 0,
              shape: RoundedRectangleBorder(
                borderRadius: BorderRadius.circular(8),
              ),
            ),
            icon: const Icon(Icons.download_rounded, size: 16),
            label: const Text(
              'تصدير ملف النسخ (PDF)',
              style: TextStyle(fontSize: 12, fontWeight: FontWeight.bold),
            ),
          ),
          const SizedBox(width: 14),

          // User Avatar
          Container(
            width: 36,
            height: 36,
            decoration: const BoxDecoration(
              color: Color(0xFF005B41),
              shape: BoxShape.circle,
            ),
            child: const Icon(
              Icons.person_outline_rounded,
              color: Colors.white,
              size: 20,
            ),
          ),
        ],
      ),
    );
  }

  // ==========================================
  // GALLERY HEADER & FILTER PILLS
  // ==========================================
  Widget _buildGalleryHeader() {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        const Text(
          'معرض الرسوم البيانية',
          style: TextStyle(
            fontSize: 24,
            fontWeight: FontWeight.w900,
            color: Color(0xFF0F172A),
          ),
        ),
        const SizedBox(height: 4),
        const Text(
          'مقارنة الأنماط البصرية الأفضل لعرض البيانات لاتخاذ القرارات الاستثمارية والتشغيلية (مبني وفق معايير Power BI و Tableau)',
          style: TextStyle(
            fontSize: 13,
            color: Color(0xFF64748B),
          ),
        ),
        const SizedBox(height: 16),

        // Filter Pills Row
        Wrap(
          spacing: 8,
          runSpacing: 8,
          children: _filterPills.map((pill) {
            final active = _activeFilter == pill['id'];
            return GestureDetector(
              onTap: () => setState(() => _activeFilter = pill['id']!),
              child: Container(
                padding:
                    const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
                decoration: BoxDecoration(
                  color: active ? const Color(0xFF005B41) : Colors.white,
                  borderRadius: BorderRadius.circular(20),
                  border: Border.all(
                    color: active
                        ? const Color(0xFF005B41)
                        : const Color(0xFFCBD5E1),
                  ),
                  boxShadow: active
                      ? [
                          BoxShadow(
                            color:
                                const Color(0xFF005B41).withValues(alpha: 0.2),
                            blurRadius: 6,
                            offset: const Offset(0, 2),
                          ),
                        ]
                      : null,
                ),
                child: Text(
                  pill['label']!,
                  style: TextStyle(
                    fontSize: 12,
                    fontWeight: active ? FontWeight.bold : FontWeight.w500,
                    color: active ? Colors.white : const Color(0xFF475569),
                  ),
                ),
              ),
            );
          }).toList(),
        ),
      ],
    );
  }

  // ==========================================
  // GROUP SECTION HEADER
  // ==========================================
  Widget _buildGroupSectionHeader({
    required String groupLetter,
    required String title,
    required String badge,
  }) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 8),
      decoration: BoxDecoration(
        color: const Color(0xFFEFF6FF),
        borderRadius: BorderRadius.circular(8),
        border: Border.all(color: const Color(0xFFDBEAFE)),
      ),
      child: Row(
        children: [
          Container(
            padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 2),
            decoration: BoxDecoration(
              color: const Color(0xFF2563EB),
              borderRadius: BorderRadius.circular(4),
            ),
            child: Text(
              groupLetter,
              style: const TextStyle(
                fontSize: 10,
                fontWeight: FontWeight.bold,
                color: Colors.white,
              ),
            ),
          ),
          const SizedBox(width: 10),
          Text(
            title,
            style: const TextStyle(
              fontSize: 13,
              fontWeight: FontWeight.w800,
              color: Color(0xFF0F172A),
            ),
          ),
          const Spacer(),
          Text(
            badge,
            style: const TextStyle(
              fontSize: 10,
              fontWeight: FontWeight.bold,
              color: Color(0xFF2563EB),
            ),
          ),
        ],
      ),
    );
  }

  // ==========================================
  // DESKTOP CARD SHELL
  // ==========================================
  Widget _buildDesktopChartCard({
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
                        fontSize: 13,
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
  // GROUP A: TIME-SERIES (3 CARDS IN ROW)
  // ==========================================
  Widget _buildGroupARow() {
    return Row(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        // 01. Line
        Expanded(
          child: _buildDesktopChartCard(
            numBadge: '01. رسم بياني خطي',
            title: 'اتجاه المبيعات عبر الأيام',
            actionWidget: Container(
              padding: const EdgeInsets.symmetric(horizontal: 6, vertical: 2),
              decoration: BoxDecoration(
                color: const Color(0xFFD1FAE5),
                borderRadius: BorderRadius.circular(4),
              ),
              child: const Text('+14.2%',
                  style: TextStyle(
                      fontSize: 9,
                      fontWeight: FontWeight.bold,
                      color: Color(0xFF065F46))),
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
          ),
        ),
        const SizedBox(width: 16),

        // 02. Area
        Expanded(
          child: _buildDesktopChartCard(
            numBadge: '02. رسم بياني مساحي',
            title: 'حجم المبيعات التراكمي عبر الزمن',
            subtitle: 'الحجم التراكمي: ${_data.areaTotalFormatted}',
            child: Column(
              children: [
                SizedBox(
                  height: 130,
                  width: double.infinity,
                  child: CustomPaint(
                    painter: AreaChartPainter(normPoints: _data.areaPoints),
                  ),
                ),
                const SizedBox(height: 8),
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
          ),
        ),
        const SizedBox(width: 16),

        // 03. Combo
        Expanded(
          child: _buildDesktopChartCard(
            numBadge: '03. رسم بياني مدمج',
            title: 'المبيعات وهوامش الربح الشهري',
            actionWidget: Container(
              padding: const EdgeInsets.symmetric(horizontal: 6, vertical: 2),
              decoration: BoxDecoration(
                color: const Color(0xFFECFDF5),
                borderRadius: BorderRadius.circular(4),
              ),
              child: Text(
                _data.comboMarginBadge,
                style: const TextStyle(
                    fontSize: 9,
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
                const SizedBox(height: 8),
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
          ),
        ),
      ],
    );
  }

  // ==========================================
  // GROUP B: COMPARISON & RANKING (4 CARDS)
  // ==========================================
  Widget _buildGroupBGrid() {
    return Row(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        // 04. Column
        Expanded(
          child: _buildDesktopChartCard(
            numBadge: '04. أعمدة رأسية',
            title: 'مقارنة المبيعات حسب الفئة',
            subtitle: _data.categoriesSubtitle,
            child: SizedBox(
              height: 140,
              child: FittedBox(
                fit: BoxFit.scaleDown,
                alignment: Alignment.bottomCenter,
                child: Row(
                  crossAxisAlignment: CrossAxisAlignment.end,
                  mainAxisAlignment: MainAxisAlignment.spaceEvenly,
                  children: _data.topCategories.map((cat) {
                    return Padding(
                      padding: const EdgeInsets.symmetric(horizontal: 4),
                      child: Column(
                        mainAxisAlignment: MainAxisAlignment.end,
                        children: [
                          Text(cat.value,
                              style: const TextStyle(
                                  fontSize: 9,
                                  fontWeight: FontWeight.bold,
                                  color: Color(0xFF0F172A))),
                          const SizedBox(height: 4),
                          Container(
                            width: 24,
                            height: 90 * cat.factor,
                            decoration: BoxDecoration(
                              color: cat.color,
                              borderRadius: BorderRadius.circular(3),
                            ),
                          ),
                          const SizedBox(height: 6),
                          Text(cat.label,
                              style: const TextStyle(
                                  fontSize: 9, color: Color(0xFF64748B))),
                        ],
                      ),
                    );
                  }).toList(),
                ),
              ),
            ),
          ),
        ),
        const SizedBox(width: 14),

        // 05. Ranked Horizontal
        Expanded(
          child: _buildDesktopChartCard(
            numBadge: '05. أعمدة أفقية',
            title: 'أفضل 5 منتجات مبيعاً',
            child: Column(
              children: _data.bestSellers.map((item) {
                return Padding(
                  padding: const EdgeInsets.only(bottom: 8),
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
                                  fontSize: 10,
                                  fontWeight: FontWeight.bold,
                                  color: Color(0xFF0F172A)),
                            ),
                          ),
                          const SizedBox(width: 6),
                          Text(item.amount,
                              style: const TextStyle(
                                  fontSize: 10,
                                  fontWeight: FontWeight.bold,
                                  color: Color(0xFF005B41))),
                        ],
                      ),
                      const SizedBox(height: 3),
                      ClipRRect(
                        borderRadius: BorderRadius.circular(3),
                        child: LinearProgressIndicator(
                          value: item.ratio,
                          minHeight: 6,
                          backgroundColor: const Color(0xFFF1F5F9),
                          valueColor: AlwaysStoppedAnimation<Color>(item.color),
                        ),
                      ),
                    ],
                  ),
                );
              }).toList(),
            ),
          ),
        ),
        const SizedBox(width: 14),

        // 06. Clustered 2023 vs 2024
        Expanded(
          child: _buildDesktopChartCard(
            numBadge: '06. أعمدة مجمعة',
            title: 'مقارنة الفترات (2023 مقابل 2024)',
            actionWidget: Row(
              mainAxisSize: MainAxisSize.min,
              children: [
                Container(
                    width: 7, height: 7, color: const Color(0xFF005B41)),
                const SizedBox(width: 3),
                const Text('2024',
                    style: TextStyle(fontSize: 9, color: Color(0xFF64748B))),
                const SizedBox(width: 6),
                Container(
                    width: 7, height: 7, color: const Color(0xFFCBD5E1)),
                const SizedBox(width: 3),
                const Text('2023',
                    style: TextStyle(fontSize: 9, color: Color(0xFF64748B))),
              ],
            ),
            child: SizedBox(
              height: 140,
              child: FittedBox(
                fit: BoxFit.scaleDown,
                alignment: Alignment.bottomCenter,
                child: Row(
                  crossAxisAlignment: CrossAxisAlignment.end,
                  mainAxisAlignment: MainAxisAlignment.spaceEvenly,
                  children: _data.groupedBranches.map((item) {
                    return Padding(
                      padding: const EdgeInsets.symmetric(horizontal: 4),
                      child: Column(
                        mainAxisAlignment: MainAxisAlignment.end,
                        children: [
                          Row(
                            crossAxisAlignment: CrossAxisAlignment.end,
                            children: [
                              Container(
                                width: 12,
                                height: 85 * item.val1,
                                decoration: const BoxDecoration(
                                  color: Color(0xFFCBD5E1),
                                  borderRadius: BorderRadius.vertical(
                                      top: Radius.circular(2)),
                                ),
                              ),
                              const SizedBox(width: 3),
                              Container(
                                width: 12,
                                height: 85 * item.val2,
                                decoration: const BoxDecoration(
                                  color: Color(0xFF005B41),
                                  borderRadius: BorderRadius.vertical(
                                      top: Radius.circular(2)),
                                ),
                              ),
                            ],
                          ),
                          const SizedBox(height: 6),
                          Text(item.label,
                              style: const TextStyle(
                                  fontSize: 9, color: Color(0xFF64748B))),
                        ],
                      ),
                    );
                  }).toList(),
                ),
              ),
            ),
          ),
        ),
        const SizedBox(width: 14),

        // 07. Stacked Bars
        Expanded(
          child: _buildDesktopChartCard(
            numBadge: '07. أعمدة مكدسة',
            title: 'مكونات المبيعات حسب الربع',
            child: SizedBox(
              height: 140,
              child: FittedBox(
                fit: BoxFit.scaleDown,
                alignment: Alignment.bottomCenter,
                child: Row(
                  crossAxisAlignment: CrossAxisAlignment.end,
                  mainAxisAlignment: MainAxisAlignment.spaceEvenly,
                  children: _data.stackedPeriods.map((item) {
                    final totalH = 90 * item.totalHeightFactor;
                    return Padding(
                      padding: const EdgeInsets.symmetric(horizontal: 4),
                      child: Column(
                        mainAxisAlignment: MainAxisAlignment.end,
                        children: [
                          Container(
                            width: 20,
                            height: totalH,
                            decoration: BoxDecoration(
                                borderRadius: BorderRadius.circular(2)),
                            clipBehavior: Clip.antiAlias,
                            child: Column(
                              children: [
                                Expanded(
                                    flex: (item.r1 * 100).round(),
                                    child:
                                        Container(color: const Color(0xFF64748B))),
                                Expanded(
                                    flex: (item.r2 * 100).round(),
                                    child:
                                        Container(color: const Color(0xFF0D9488))),
                                Expanded(
                                    flex: (item.r3 * 100).round(),
                                    child:
                                        Container(color: const Color(0xFF005B41))),
                              ],
                            ),
                          ),
                          const SizedBox(height: 6),
                          Text(item.label,
                              style: const TextStyle(
                                  fontSize: 9, color: Color(0xFF64748B))),
                        ],
                      ),
                    );
                  }).toList(),
                ),
              ),
            ),
          ),
        ),
      ],
    );
  }

  // ==========================================
  // GROUP C: COMPOSITION & CONTRIBUTION (4 CARDS)
  // ==========================================
  Widget _buildGroupCGrid() {
    return Row(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        // 08. Donut
        Expanded(
          child: _buildDesktopChartCard(
            numBadge: '08. رسم بياني حلقي',
            title: 'توزيع المبيعات حسب الدفع',
            child: Column(
              children: [
                SizedBox(
                  width: 90,
                  height: 90,
                  child: Stack(
                    alignment: Alignment.center,
                    children: [
                      CustomPaint(
                        size: const Size(90, 90),
                        painter:
                            DonutChartPainter(segments: _data.donutSegments),
                      ),
                      Text(_data.donutTotalFormatted,
                          style: const TextStyle(
                              fontSize: 10,
                              fontWeight: FontWeight.w900,
                              color: Color(0xFF0F172A))),
                    ],
                  ),
                ),
                const SizedBox(height: 10),
                for (final seg in _data.donutSegments) ...[
                  Row(
                    children: [
                      Container(
                          width: 6,
                          height: 6,
                          decoration: BoxDecoration(
                              color: seg.color, shape: BoxShape.circle)),
                      const SizedBox(width: 4),
                      Text(seg.label,
                          style: const TextStyle(
                              fontSize: 9, color: Color(0xFF475569))),
                      const Spacer(),
                      Text('${(seg.pct * 100).toStringAsFixed(0)}%',
                          style: const TextStyle(
                              fontSize: 9,
                              fontWeight: FontWeight.bold,
                              color: Color(0xFF0F172A))),
                    ],
                  ),
                  const SizedBox(height: 2),
                ],
              ],
            ),
          ),
        ),
        const SizedBox(width: 14),

        // 09. Pie
        Expanded(
          child: _buildDesktopChartCard(
            numBadge: '09. رسم بياني دائري',
            title: 'نسب المبيعات حسب الفئات',
            child: Column(
              children: [
                SizedBox(
                  width: 85,
                  height: 85,
                  child: CustomPaint(
                    size: const Size(85, 85),
                    painter: PieChartPainter(segments: _data.pieSegments),
                  ),
                ),
                const SizedBox(height: 12),
                for (final slice in _data.pieSegments) ...[
                  Row(
                    children: [
                      Container(
                          width: 8,
                          height: 8,
                          decoration: BoxDecoration(
                              color: slice.color,
                              borderRadius: BorderRadius.circular(2))),
                      const SizedBox(width: 4),
                      Text(slice.label,
                          style: const TextStyle(
                              fontSize: 9, color: Color(0xFF475569))),
                      const Spacer(),
                      Text('${(slice.pct * 100).toStringAsFixed(0)}%',
                          style: const TextStyle(
                              fontSize: 9,
                              fontWeight: FontWeight.bold,
                              color: Color(0xFF0F172A))),
                    ],
                  ),
                  const SizedBox(height: 3),
                ],
              ],
            ),
          ),
        ),
        const SizedBox(width: 14),

        // 10. Treemap
        Expanded(
          child: _buildDesktopChartCard(
            numBadge: '10. خريطة شجرة',
            title: 'مساهمة الفئات والمنتجات',
            child: SizedBox(
              height: 140,
              child: Row(
                children: [
                  Expanded(
                    flex: 55,
                    child: Container(
                      padding: const EdgeInsets.all(8),
                      decoration: BoxDecoration(
                        color: const Color(0xFF005B41),
                        borderRadius: BorderRadius.circular(4),
                      ),
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(_data.treemap.block1Title,
                              style: const TextStyle(
                                  color: Colors.white,
                                  fontSize: 10,
                                  fontWeight: FontWeight.bold)),
                          Text(_data.treemap.block1Amount,
                              style: const TextStyle(
                                  color: Colors.white,
                                  fontSize: 12,
                                  fontWeight: FontWeight.w900)),
                          const Spacer(),
                          Text(_data.treemap.block1Subtitle,
                              style: const TextStyle(
                                  color: Colors.white70, fontSize: 8)),
                        ],
                      ),
                    ),
                  ),
                  const SizedBox(width: 4),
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
                              borderRadius: BorderRadius.circular(4),
                            ),
                            child: Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                Text(_data.treemap.block2Title,
                                    style: const TextStyle(
                                        color: Colors.white,
                                        fontSize: 9,
                                        fontWeight: FontWeight.bold)),
                                Text(_data.treemap.block2Amount,
                                    style: const TextStyle(
                                        color: Colors.white,
                                        fontSize: 10,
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
                                    borderRadius: BorderRadius.circular(4),
                                  ),
                                  child: Text(_data.treemap.block3Title,
                                      style: const TextStyle(
                                          color: Colors.white, fontSize: 8)),
                                ),
                              ),
                              const SizedBox(width: 4),
                              Expanded(
                                child: Container(
                                  padding: const EdgeInsets.all(4),
                                  decoration: BoxDecoration(
                                    color: const Color(0xFF64748B),
                                    borderRadius: BorderRadius.circular(4),
                                  ),
                                  child: Text(_data.treemap.block4Title,
                                      style: const TextStyle(
                                          color: Colors.white, fontSize: 8)),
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
          ),
        ),
        const SizedBox(width: 14),

        // 11. Waterfall
        Expanded(
          child: _buildDesktopChartCard(
            numBadge: '11. مخطط الشلال',
            title: 'من الإيرادات لمجمل الربح',
            child: SizedBox(
              height: 140,
              child: Row(
                crossAxisAlignment: CrossAxisAlignment.end,
                mainAxisAlignment: MainAxisAlignment.spaceEvenly,
                children: [
                  _buildWaterfallBar('الإيراد', _data.revenueStr, 85,
                      const Color(0xFF005B41)),
                  _buildWaterfallBar('التكلفة', _data.cogsStr, 50,
                      const Color(0xFFDC2626),
                      offsetY: 35),
                  _buildWaterfallBar('المصاريف', _data.discountsStr, 25,
                      const Color(0xFFDC2626),
                      offsetY: 25),
                  _buildWaterfallBar('الربح', _data.grossProfitStr, 40,
                      const Color(0xFF0D9488)),
                ],
              ),
            ),
          ),
        ),
      ],
    );
  }

  Widget _buildWaterfallBar(String label, String amount, double height,
      Color color, {double offsetY = 0}) {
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
          width: 22,
          height: height,
          decoration: BoxDecoration(
              color: color, borderRadius: BorderRadius.circular(2)),
        ),
        const SizedBox(height: 4),
        Text(label,
            style:
                const TextStyle(fontSize: 8, color: Color(0xFF64748B))),
      ],
    );
  }

  // ==========================================
  // GROUP D: RELATIONSHIP & DISTRIBUTION (4 CARDS)
  // ==========================================
  Widget _buildGroupDGrid() {
    return Row(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        // 12. Scatter
        Expanded(
          child: _buildDesktopChartCard(
            numBadge: '12. مخطط الانتشار',
            title: 'السعر مقابل الكمية المباعة',
            child: Column(
              children: [
                SizedBox(
                  height: 120,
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
                      child: Text(
                        _data.scatterBottomRight,
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                        style: const TextStyle(
                            fontSize: 8, color: Color(0xFF64748B)),
                      ),
                    ),
                    const SizedBox(width: 4),
                    Flexible(
                      child: Text(
                        _data.scatterBottomLeft,
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                        style: const TextStyle(
                            fontSize: 8, color: Color(0xFF64748B)),
                      ),
                    ),
                  ],
                ),
              ],
            ),
          ),
        ),
        const SizedBox(width: 14),

        // 13. Histogram
        Expanded(
          child: _buildDesktopChartCard(
            numBadge: '13. المدرج التكراري',
            title: 'توزيع قيم الفواتير الشرائية',
            child: SizedBox(
              height: 130,
              child: FittedBox(
                fit: BoxFit.scaleDown,
                alignment: Alignment.bottomCenter,
                child: Row(
                  crossAxisAlignment: CrossAxisAlignment.end,
                  mainAxisAlignment: MainAxisAlignment.spaceEvenly,
                  children: _data.histogramBins.map((bin) {
                    return Padding(
                      padding: const EdgeInsets.symmetric(horizontal: 3),
                      child: Column(
                        mainAxisAlignment: MainAxisAlignment.end,
                        children: [
                          Text(bin.count,
                              style: const TextStyle(
                                  fontSize: 8,
                                  fontWeight: FontWeight.bold,
                                  color: Color(0xFF0F172A))),
                          const SizedBox(height: 2),
                          Container(
                            width: 22,
                            height: 70 * bin.height,
                            decoration: BoxDecoration(
                              color: bin.isPeak
                                  ? const Color(0xFF005B41)
                                  : const Color(0xFF0D9488)
                                      .withValues(alpha: 0.6),
                              borderRadius: const BorderRadius.vertical(
                                  top: Radius.circular(2)),
                            ),
                          ),
                          const SizedBox(height: 4),
                          Text(bin.label,
                              style: const TextStyle(
                                  fontSize: 8, color: Color(0xFF64748B))),
                        ],
                      ),
                    );
                  }).toList(),
                ),
              ),
            ),
          ),
        ),
        const SizedBox(width: 14),

        // 14. Box Plot
        Expanded(
          child: _buildDesktopChartCard(
            numBadge: '14. الصندوق والطرفين',
            title: 'توزيع الأسعار وانكشاف القنوات',
            child: Column(
              children: [
                SizedBox(
                  height: 40,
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
                const SizedBox(height: 10),
                SizedBox(
                  height: 40,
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
              ],
            ),
          ),
        ),
        const SizedBox(width: 14),

        // 15. Heatmap
        Expanded(
          child: _buildDesktopChartCard(
            numBadge: '15. الخريطة الحرارية',
            title: 'ذروة المبيعات باليوم والساعة',
            child: Column(
              children: [
                for (final day in _data.heatmapDays) ...[
                  Padding(
                    padding: const EdgeInsets.only(bottom: 3),
                    child: Row(
                      children: [
                        SizedBox(
                          width: 32,
                          child: Text(
                            day.day,
                            style: TextStyle(
                              fontSize: 8,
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
                              height: 15,
                              margin:
                                  const EdgeInsets.symmetric(horizontal: 1),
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
          ),
        ),
      ],
    );
  }

  // ==========================================
  // GROUP E: ADVANCED ANALYTICS (2 CARDS)
  // ==========================================
  Widget _buildGroupERow() {
    return Row(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        // 16. Pareto
        Expanded(
          child: _buildDesktopChartCard(
            numBadge: '16. مخطط باريتو (Pareto)',
            title: 'مساهمة المنتجات التراكمية في المبيعات',
            actionWidget: Container(
              padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 3),
              decoration: BoxDecoration(
                color: const Color(0xFFECFDF5),
                borderRadius: BorderRadius.circular(4),
              ),
              child: const Text('قاعدة 80/20',
                  style: TextStyle(
                      fontSize: 9,
                      fontWeight: FontWeight.bold,
                      color: Color(0xFF065F46))),
            ),
            child: Column(
              children: [
                SizedBox(
                  height: 130,
                  width: double.infinity,
                  child: CustomPaint(
                    painter: ParetoChartPainter(items: _data.paretoItems),
                  ),
                ),
                const SizedBox(height: 6),
                Row(
                  mainAxisAlignment: MainAxisAlignment.spaceAround,
                  children: _data.paretoItems
                      .map((it) => Text(it.label,
                          style: const TextStyle(
                              fontSize: 8, color: Color(0xFF64748B))))
                      .toList(),
                ),
              ],
            ),
          ),
        ),
        const SizedBox(width: 16),

        // 17. Bullet Chart
        Expanded(
          child: _buildDesktopChartCard(
            numBadge: '17. المؤشر النقطي (Bullet Chart)',
            title: 'مخطط المؤشر النقطي لمبيعات الفئات مقابل الهدف',
            child: Column(
              children: [
                _buildBulletItem(_data.bullet1),
                const SizedBox(height: 16),
                _buildBulletItem(_data.bullet2),
              ],
            ),
          ),
        ),
      ],
    );
  }

  Widget _buildBulletItem(BulletMetricItem item) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Row(
          mainAxisAlignment: MainAxisAlignment.spaceBetween,
          children: [
            Text(item.title,
                style: const TextStyle(
                    fontSize: 11,
                    fontWeight: FontWeight.bold,
                    color: Color(0xFF0F172A))),
            Text(item.ratioStr,
                style: const TextStyle(
                    fontSize: 10,
                    fontWeight: FontWeight.bold,
                    color: Color(0xFF005B41))),
          ],
        ),
        const SizedBox(height: 6),
        Stack(
          alignment: Alignment.centerLeft,
          children: [
            Container(
              height: 16,
              decoration: BoxDecoration(
                color: const Color(0xFFE2E8F0),
                borderRadius: BorderRadius.circular(3),
              ),
            ),
            FractionallySizedBox(
              widthFactor: item.actualWidthFactor.clamp(0.0, 1.0),
              child: Container(
                height: 10,
                decoration: BoxDecoration(
                  color: item.barColor,
                  borderRadius: BorderRadius.circular(2),
                ),
              ),
            ),
            Positioned(
              left: (item.targetMarkerFactor * 320).clamp(10.0, 310.0),
              child: Container(
                width: 3,
                height: 20,
                color: const Color(0xFFDC2626),
              ),
            ),
          ],
        ),
        const SizedBox(height: 3),
        Text(item.targetLabel,
            style:
                const TextStyle(fontSize: 9, color: Color(0xFF64748B))),
      ],
    );
  }

  // ==========================================
  // BOTTOM ENGINE BANNER
  // ==========================================
  Widget _buildEngineBanner() {
    return Container(
      padding: const EdgeInsets.all(20),
      decoration: BoxDecoration(
        color: const Color(0xFF0F172A),
        borderRadius: BorderRadius.circular(16),
      ),
      child: Row(
        children: [
          const StockMindLogoIcon(size: 44, borderRadius: 12),
          const SizedBox(width: 16),
          const Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  'محرك الرسوم والتصور التفاعلي StockMind Engine',
                  style: TextStyle(
                    fontSize: 14,
                    fontWeight: FontWeight.bold,
                    color: Colors.white,
                  ),
                ),
                SizedBox(height: 4),
                Text(
                  'خضوع لجميع معايير التصميم العالمي للذكاء المالي معتمد من أفضل منصات ذكاء الأعمال (Power BI & Tableau) بدعم تقنيات Flutter.',
                  style: TextStyle(
                    fontSize: 11,
                    color: Color(0xFF94A3B8),
                    height: 1.4,
                  ),
                ),
              ],
            ),
          ),
          const SizedBox(width: 20),
          Wrap(
            spacing: 8,
            children: [
              _buildEngineTag('أداء فائق 60fps'),
              _buildEngineTag('دقة وتوافق 100%'),
              _buildEngineTag('دعم كامل للعربية'),
            ],
          ),
        ],
      ),
    );
  }

  Widget _buildEngineTag(String text) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
      decoration: BoxDecoration(
        color: Colors.white.withValues(alpha: 0.1),
        borderRadius: BorderRadius.circular(6),
        border: Border.all(color: Colors.white.withValues(alpha: 0.15)),
      ),
      child: Text(
        text,
        style: const TextStyle(
          fontSize: 10,
          fontWeight: FontWeight.bold,
          color: Color(0xFFA3FAEF),
        ),
      ),
    );
  }
}
