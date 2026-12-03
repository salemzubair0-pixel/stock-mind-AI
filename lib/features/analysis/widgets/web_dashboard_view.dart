import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import '../../../core/models/analysis_result_model.dart';
import '../../../core/services/pdf_report_service.dart';
import '../models/dashboard_chart_data.dart';
import 'dashboard_chart_painters.dart';
import 'stockmind_logo_icon.dart';
import '../../smart_analyst/screens/smart_analyst_screen.dart';

/// Full Web Overview Dashboard implementing HTML 1 and HTML 2 specifications.
/// Includes Fixed Right Sidebar (288px RTL), Fixed Top Header with backdrop blur,
/// Executive Header & Context, 4 KPI cards, Sales Trend & Top Products Analytical Core,
/// Operational Grid (Inventory, Alerts, AI Insights), Data Quality Card,
/// and the 18 specialized Dashboard Charts Gallery with interactive tabs.
class WebDashboardView extends StatefulWidget {
  final AnalysisResultModel? result;
  final VoidCallback? onUploadNewFile;
  final VoidCallback? onExport;

  const WebDashboardView({
    super.key,
    this.result,
    this.onUploadNewFile,
    this.onExport,
  });

  @override
  State<WebDashboardView> createState() => _WebDashboardViewState();
}

class _WebDashboardViewState extends State<WebDashboardView> {
  late DashboardChartData _data;

  // Active Sidebar Nav Item
  String _activeNav = 'analytics-dashboard';

  // Sales Trend chart period toggle: 'weekly', 'monthly', 'quarterly'
  String _trendPeriod = 'monthly';

  // Selected Filter for the 18 Charts Gallery: 'all', 'group-a', 'group-b', 'group-c', 'group-d', 'group-e'
  String _activeGalleryFilter = 'all';

  final ScrollController _scrollController = ScrollController();
  final GlobalKey _gallerySectionKey = GlobalKey();

  @override
  void initState() {
    super.initState();
    _data = DashboardChartData.fromResult(widget.result);
  }

  @override
  void didUpdateWidget(covariant WebDashboardView oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (oldWidget.result != widget.result) {
      _data = DashboardChartData.fromResult(widget.result);
    }
  }

  @override
  void dispose() {
    _scrollController.dispose();
    super.dispose();
  }

  void _scrollToGallery() {
    final context = _gallerySectionKey.currentContext;
    if (context != null) {
      Scrollable.ensureVisible(
        context,
        duration: const Duration(milliseconds: 500),
        curve: Curves.easeInOutCubic,
      );
    }
  }

  @override
  Widget build(BuildContext context) {
    return Directionality(
      textDirection: TextDirection.rtl,
      child: Scaffold(
        backgroundColor: const Color(0xFFF8F9FF),
        body: Stack(
          children: [
            // ---------------------------------------------------------------
            // Main Content Area (offset by 288px sidebar on right in RTL)
            // ---------------------------------------------------------------
            Positioned.fill(
              right: 288,
              child: Column(
                children: [
                  // Fixed Web Header (h-16 / 64px)
                  _buildWebHeader(),

                  // Scrollable Main Content
                  Expanded(
                    child: SingleChildScrollView(
                      controller: _scrollController,
                      physics: const BouncingScrollPhysics(),
                      padding: const EdgeInsets.symmetric(horizontal: 32, vertical: 24),
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.stretch,
                        children: [
                          // 1. Header & Context Section
                          _buildHeaderContextSection(),
                          const SizedBox(height: 24),

                          // 2. 4 Metric KPI Cards Grid
                          _buildKpiGrid(),
                          const SizedBox(height: 24),

                          // 3. Analytical Core: Sales Trend Chart (7 cols) + Top Products (5 cols)
                          _buildAnalyticalCoreSection(),
                          const SizedBox(height: 24),

                          // 4. Operational Grid: Inventory, Alerts, AI Insights (3 cards)
                          _buildOperationalGridSection(),
                          const SizedBox(height: 24),

                          // 5. Data Quality & File Specifications Card
                          _buildDataQualityCard(),
                          const SizedBox(height: 28),

                          // 6. The 18 Dashboard Charts Gallery (from HTML 2)
                          Container(
                            key: _gallerySectionKey,
                            child: _buildGallerySection(),
                          ),
                          const SizedBox(height: 24),

                          // 7. Bottom Navigation & Action Bar
                          _buildBottomActionBar(),
                          const SizedBox(height: 24),

                          // 8. Footer
                          _buildWebFooter(),
                          const SizedBox(height: 20),
                        ],
                      ),
                    ),
                  ),
                ],
              ),
            ),

            // ---------------------------------------------------------------
            // Fixed Right Sidebar (288px width)
            // ---------------------------------------------------------------
            Positioned(
              right: 0,
              top: 0,
              bottom: 0,
              width: 288,
              child: _buildRightSidebar(),
            ),
          ],
        ),
      ),
    );
  }

  // =========================================================================
  // Fixed Right Sidebar (w-72 / 288px)
  // =========================================================================

  Widget _buildRightSidebar() {
    return Container(
      width: 288,
      decoration: BoxDecoration(
        color: Colors.white,
        border: const Border(
          left: BorderSide(color: Color(0xFFE5EEFF), width: 1),
        ),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withValues(alpha: 0.04),
            blurRadius: 10,
            offset: const Offset(-2, 0),
          ),
        ],
      ),
      child: Column(
        children: [
          // Logo & Brand Header
          Container(
            height: 64,
            padding: const EdgeInsets.symmetric(horizontal: 16),
            decoration: const BoxDecoration(
              border: Border(bottom: BorderSide(color: Color(0xFFEFF4FF), width: 1)),
            ),
            child: Row(
              children: [
                const StockMindLogoIcon(size: 34, borderRadius: 8),
                const SizedBox(width: 10),
                Expanded(
                  child: Column(
                    mainAxisAlignment: MainAxisAlignment.center,
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: const [
                      Text(
                        'StockMind AI',
                        style: TextStyle(
                          fontSize: 16,
                          fontWeight: FontWeight.bold,
                          color: Color(0xFF005C55),
                          height: 1.1,
                        ),
                      ),
                      SizedBox(height: 2),
                      Text(
                        'منصة التحليلات المالية الذكية',
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                        style: TextStyle(
                          fontSize: 11,
                          color: Color(0xFF3E4947),
                        ),
                      ),
                    ],
                  ),
                ),
              ],
            ),
          ),

          // Nav Items
          Expanded(
            child: ListView(
              padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 12),
              children: [
                _buildSidebarNavItem(
                  id: 'analytics-dashboard',
                  icon: Icons.analytics_outlined,
                  title: 'لوحة التحليل',
                  isActive: _activeNav == 'analytics-dashboard',
                  onTap: () {
                    setState(() => _activeNav = 'analytics-dashboard');
                    _scrollController.animateTo(
                      0,
                      duration: const Duration(milliseconds: 400),
                      curve: Curves.easeOut,
                    );
                  },
                ),
                _buildSidebarNavItem(
                  id: 'chart-gallery',
                  icon: Icons.stacked_bar_chart_outlined,
                  title: 'معرض الرسوم (18 نموذج)',
                  badge: '18',
                  isActive: _activeNav == 'chart-gallery',
                  onTap: () {
                    setState(() => _activeNav = 'chart-gallery');
                    _scrollToGallery();
                  },
                ),
                _buildSidebarNavItem(
                  id: 'sales-analysis',
                  icon: Icons.query_stats_outlined,
                  title: 'تحليل المبيعات',
                  isActive: _activeNav == 'sales-analysis',
                  onTap: () => setState(() => _activeNav = 'sales-analysis'),
                ),
                _buildSidebarNavItem(
                  id: 'products-and-categories',
                  icon: Icons.category_outlined,
                  title: 'المنتجات والفئات',
                  isActive: _activeNav == 'products-and-categories',
                  onTap: () => setState(() => _activeNav = 'products-and-categories'),
                ),
                _buildSidebarNavItem(
                  id: 'inventory-analysis',
                  icon: Icons.inventory_2_outlined,
                  title: 'تحليل المخزون',
                  isActive: _activeNav == 'inventory-analysis',
                  onTap: () => setState(() => _activeNav = 'inventory-analysis'),
                ),
                _buildSidebarNavItem(
                  id: 'alerts-and-recommendations',
                  icon: Icons.notifications_active_outlined,
                  title: 'التنبيهات والتوصيات',
                  badge: '2 عاجل',
                  badgeColor: const Color(0xFFFFDAD6),
                  badgeTextColor: const Color(0xFFBA1A1A),
                  isActive: _activeNav == 'alerts-and-recommendations',
                  onTap: () => setState(() => _activeNav = 'alerts-and-recommendations'),
                ),
                _buildSidebarNavItem(
                  id: 'ai-market-analyst',
                  icon: Icons.psychology_rounded,
                  title: 'المحلل الذكي',
                  badge: 'AI PRO',
                  badgeColor: const Color(0xFFE5EEFF),
                  badgeTextColor: const Color(0xFF005C55),
                  isActive: _activeNav == 'ai-market-analyst',
                  onTap: () {
                    setState(() => _activeNav = 'ai-market-analyst');
                    Navigator.of(context).push(
                      MaterialPageRoute(
                        builder: (ctx) => SmartAnalystScreen(
                          fileName: _data.fileName,
                          onBackToDashboard: () => Navigator.of(ctx).pop(),
                        ),
                      ),
                    );
                  },
                ),
                _buildSidebarNavItem(
                  id: 'data-quality',
                  icon: Icons.verified_outlined,
                  title: 'جودة البيانات',
                  badge: '99.8%',
                  isActive: _activeNav == 'data-quality',
                  onTap: () => setState(() => _activeNav = 'data-quality'),
                ),
                _buildSidebarNavItem(
                  id: 'analytics-log',
                  icon: Icons.history_outlined,
                  title: 'سجل التحليلات',
                  isActive: _activeNav == 'analytics-log',
                  onTap: () => setState(() => _activeNav = 'analytics-log'),
                ),

                const SizedBox(height: 16),

                // AI Engine Status Box (from HTML 2)
                Container(
                  padding: const EdgeInsets.all(12),
                  decoration: BoxDecoration(
                    color: const Color(0xFFEFF4FF),
                    borderRadius: BorderRadius.circular(12),
                    border: Border.all(color: const Color(0xFFDCE9FF)),
                  ),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Row(
                        children: const [
                          Icon(Icons.auto_awesome, size: 16, color: Color(0xFF0F766E)),
                          SizedBox(width: 6),
                          Text(
                            'محرك الذكاء المتقدم',
                            style: TextStyle(
                              fontSize: 12,
                              fontWeight: FontWeight.bold,
                              color: Color(0xFF0F766E),
                            ),
                          ),
                        ],
                      ),
                      const SizedBox(height: 4),
                      const Text(
                        'نموذج الاستقراء الإحصائي نشط وجاهز للتحديث الفوري.',
                        style: TextStyle(
                          fontSize: 11,
                          color: Color(0xFF3E4947),
                          height: 1.4,
                        ),
                      ),
                    ],
                  ),
                ),
              ],
            ),
          ),

          // Settings at Bottom
          Container(
            padding: const EdgeInsets.all(12),
            decoration: const BoxDecoration(
              border: Border(top: BorderSide(color: Color(0xFFEFF4FF), width: 1)),
            ),
            child: _buildSidebarNavItem(
              id: 'settings',
              icon: Icons.settings_outlined,
              title: 'الإعدادات',
              isActive: _activeNav == 'settings',
              onTap: () => setState(() => _activeNav = 'settings'),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildSidebarNavItem({
    required String id,
    required IconData icon,
    required String title,
    String? badge,
    Color? badgeColor,
    Color? badgeTextColor,
    required bool isActive,
    required VoidCallback onTap,
  }) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 4),
      child: Material(
        color: Colors.transparent,
        child: InkWell(
          onTap: onTap,
          borderRadius: BorderRadius.circular(10),
          child: Container(
            padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 9),
            decoration: BoxDecoration(
              color: isActive ? const Color(0xFF0F766E) : Colors.transparent,
              borderRadius: BorderRadius.circular(10),
              boxShadow: isActive
                  ? [
                      BoxShadow(
                        color: const Color(0xFF0F766E).withValues(alpha: 0.25),
                        blurRadius: 6,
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
                  color: isActive ? const Color(0xFFA3FAEF) : const Color(0xFF3E4947),
                ),
                const SizedBox(width: 10),
                Expanded(
                  child: Text(
                    title,
                    style: TextStyle(
                      fontSize: 13,
                      fontWeight: isActive ? FontWeight.bold : FontWeight.w500,
                      color: isActive ? Colors.white : const Color(0xFF0B1C30),
                    ),
                  ),
                ),
                if (badge != null) ...[
                  Container(
                    padding: const EdgeInsets.symmetric(horizontal: 6, vertical: 2),
                    decoration: BoxDecoration(
                      color: badgeColor ?? (isActive ? Colors.white.withValues(alpha: 0.2) : const Color(0xFFE5EEFF)),
                      borderRadius: BorderRadius.circular(10),
                    ),
                    child: Text(
                      badge,
                      style: TextStyle(
                        fontSize: 10,
                        fontWeight: FontWeight.bold,
                        color: badgeTextColor ?? (isActive ? Colors.white : const Color(0xFF005C55)),
                      ),
                    ),
                  ),
                ],
              ],
            ),
          ),
        ),
      ),
    );
  }

  // =========================================================================
  // Fixed Top Web Header (h-16 / 64px)
  // =========================================================================

  Widget _buildWebHeader() {
    return Container(
      height: 64,
      padding: const EdgeInsets.symmetric(horizontal: 32),
      decoration: BoxDecoration(
        color: Colors.white.withValues(alpha: 0.92),
        border: const Border(bottom: BorderSide(color: Color(0xFFE2E8F0), width: 1)),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withValues(alpha: 0.03),
            blurRadius: 8,
            offset: const Offset(0, 1),
          ),
        ],
      ),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: [
          // File Status Badge Pill
          Row(
            children: [
              Container(
                padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 6),
                decoration: BoxDecoration(
                  color: const Color(0xFFEFF4FF),
                  borderRadius: BorderRadius.circular(20),
                  border: Border.all(color: const Color(0xFFDCE9FF)),
                ),
                child: Row(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    const Icon(Icons.description_outlined, size: 16, color: Color(0xFF005C55)),
                    const SizedBox(width: 6),
                    Text(
                      _data.fileName,
                      style: const TextStyle(
                        fontSize: 12.5,
                        fontWeight: FontWeight.bold,
                        color: Color(0xFF0B1C30),
                      ),
                    ),
                    const SizedBox(width: 8),
                    Container(
                      padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 2),
                      decoration: BoxDecoration(
                        color: const Color(0xFF6CF8BB).withValues(alpha: 0.5),
                        borderRadius: BorderRadius.circular(12),
                      ),
                      child: Row(
                        mainAxisSize: MainAxisSize.min,
                        children: [
                          Container(
                            width: 6,
                            height: 6,
                            decoration: const BoxDecoration(
                              color: Color(0xFF006C49),
                              shape: BoxShape.circle,
                            ),
                          ),
                          const SizedBox(width: 4),
                          const Text(
                            'اكتمل التحليل',
                            style: TextStyle(
                              fontSize: 11,
                              fontWeight: FontWeight.bold,
                              color: Color(0xFF00714D),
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

          // Actions on Left (in RTL)
          Row(
            children: [
              // Upload New File Button
              ElevatedButton.icon(
                onPressed: widget.onUploadNewFile,
                icon: const Icon(Icons.cloud_upload_outlined, size: 17, color: Colors.white),
                label: const Text(
                  'رفع ملف جديد / تحليل جديد',
                  style: TextStyle(fontSize: 12.5, fontWeight: FontWeight.bold, color: Colors.white),
                ),
                style: ElevatedButton.styleFrom(
                  backgroundColor: const Color(0xFF005C55),
                  elevation: 0,
                  padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 10),
                  shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(8)),
                ),
              ),
              const SizedBox(width: 12),

              // Language Selector
              Container(
                padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 6),
                decoration: BoxDecoration(
                  color: const Color(0xFFEFF4FF),
                  borderRadius: BorderRadius.circular(8),
                ),
                child: Row(
                  mainAxisSize: MainAxisSize.min,
                  children: const [
                    Icon(Icons.translate, size: 16, color: Color(0xFF3E4947)),
                    SizedBox(width: 4),
                    Text(
                      'العربية',
                      style: TextStyle(fontSize: 11.5, fontWeight: FontWeight.bold, color: Color(0xFF3E4947)),
                    ),
                  ],
                ),
              ),
              const SizedBox(width: 12),

              // User Profile Info
              Row(
                children: [
                  Column(
                    crossAxisAlignment: CrossAxisAlignment.end,
                    mainAxisSize: MainAxisSize.min,
                    children: const [
                      Text(
                        'د. كريم العتيبي',
                        style: TextStyle(fontSize: 12, fontWeight: FontWeight.bold, color: Color(0xFF0B1C30)),
                      ),
                      Text(
                        'كبير الاستراتيجيين',
                        style: TextStyle(fontSize: 10, color: Color(0xFF64748B)),
                      ),
                    ],
                  ),
                  const SizedBox(width: 8),
                  Container(
                    width: 32,
                    height: 32,
                    decoration: const BoxDecoration(
                      color: Color(0xFF005C55),
                      shape: BoxShape.circle,
                    ),
                    child: const Icon(Icons.person_outline, size: 18, color: Colors.white),
                  ),
                ],
              ),
            ],
          ),
        ],
      ),
    );
  }

  // =========================================================================
  // 1. Header & Context Section
  // =========================================================================

  Widget _buildHeaderContextSection() {
    return Container(
      padding: const EdgeInsets.all(24),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(16),
        border: Border.all(color: const Color(0xFFE5EEFF), width: 1),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withValues(alpha: 0.03),
            blurRadius: 10,
            offset: const Offset(0, 2),
          ),
        ],
      ),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.center,
        children: [
          // Text Details
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Row(
                  crossAxisAlignment: CrossAxisAlignment.center,
                  children: [
                    const Text(
                      'لوحة نتائج التحليل',
                      style: TextStyle(
                        fontSize: 26,
                        fontWeight: FontWeight.bold,
                        color: Color(0xFF0B1C30),
                        letterSpacing: -0.4,
                      ),
                    ),
                    const SizedBox(width: 12),
                    Container(
                      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
                      decoration: BoxDecoration(
                        color: const Color(0xFF6CF8BB).withValues(alpha: 0.35),
                        borderRadius: BorderRadius.circular(16),
                      ),
                      child: Row(
                        mainAxisSize: MainAxisSize.min,
                        children: [
                          Container(
                            width: 7,
                            height: 7,
                            decoration: const BoxDecoration(
                              color: Color(0xFF006C49),
                              shape: BoxShape.circle,
                            ),
                          ),
                          const SizedBox(width: 5),
                          const Text(
                            'اكتمل التحليل بنجاح',
                            style: TextStyle(
                              fontSize: 11.5,
                              fontWeight: FontWeight.bold,
                              color: Color(0xFF00714D),
                            ),
                          ),
                        ],
                      ),
                    ),
                    const SizedBox(width: 8),
                    Container(
                      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
                      decoration: BoxDecoration(
                        color: const Color(0xFFDCE9FF),
                        borderRadius: BorderRadius.circular(8),
                      ),
                      child: Row(
                        mainAxisSize: MainAxisSize.min,
                        children: [
                          const Icon(Icons.table_chart_outlined, size: 14, color: Color(0xFF005C55)),
                          const SizedBox(width: 4),
                          Text(
                            _data.fileName,
                            style: const TextStyle(
                              fontSize: 11.5,
                              fontWeight: FontWeight.w600,
                              color: Color(0xFF0B1C30),
                            ),
                          ),
                        ],
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 6),
                const Text(
                  'نظرة شاملة ومحققة بالذكاء الاصطناعي على أداء المبيعات، مؤشرات المخزون والتوصيات التشغيلية الذكية',
                  style: TextStyle(
                    fontSize: 13.5,
                    color: Color(0xFF3E4947),
                  ),
                ),
                const SizedBox(height: 8),
                Row(
                  children: [
                    const Icon(Icons.date_range_outlined, size: 15, color: Color(0xFF6E7977)),
                    const SizedBox(width: 4),
                    Text(
                      'الفترة المكتشفة: ${_data.dateRangeFormatted}',
                      style: const TextStyle(
                        fontSize: 12,
                        fontWeight: FontWeight.bold,
                        color: Color(0xFF0B1C30),
                      ),
                    ),
                    const Padding(
                      padding: EdgeInsets.symmetric(horizontal: 8),
                      child: Text('•', style: TextStyle(color: Color(0xFFBDC9C6))),
                    ),
                    const Icon(Icons.fact_check_outlined, size: 15, color: Color(0xFF6E7977)),
                    const SizedBox(width: 4),
                    Text(
                      'عدد الحركات المحللة: ${_data.totalRows} معاملة موثقة',
                      style: const TextStyle(
                        fontSize: 12,
                        fontWeight: FontWeight.bold,
                        color: Color(0xFF0B1C30),
                      ),
                    ),
                  ],
                ),
              ],
            ),
          ),

          // Actions
          Row(
            children: [
              OutlinedButton.icon(
                onPressed: widget.onExport ?? () {
                  ScaffoldMessenger.of(context).showSnackBar(
                    const SnackBar(
                      content: Text('جاري تصدير التقرير التنفيذي...'),
                      backgroundColor: Color(0xFF005C55),
                    ),
                  );
                },
                icon: const Icon(Icons.download_outlined, size: 18, color: Color(0xFF005C55)),
                label: const Text(
                  'تصدير التقرير التنفيذي',
                  style: TextStyle(fontSize: 13, fontWeight: FontWeight.bold, color: Color(0xFF0B1C30)),
                ),
                style: OutlinedButton.styleFrom(
                  backgroundColor: Colors.white,
                  side: const BorderSide(color: Color(0xFFCBD5E1)),
                  padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
                  shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(10)),
                ),
              ),
              const SizedBox(width: 10),
              ElevatedButton.icon(
                onPressed: widget.onUploadNewFile,
                icon: const Icon(Icons.add_circle_outline, size: 18, color: Colors.white),
                label: const Text(
                  'تحليل ملف جديد',
                  style: TextStyle(fontSize: 13, fontWeight: FontWeight.bold, color: Colors.white),
                ),
                style: ElevatedButton.styleFrom(
                  backgroundColor: const Color(0xFF005C55),
                  elevation: 1,
                  padding: const EdgeInsets.symmetric(horizontal: 18, vertical: 12),
                  shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(10)),
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }

  // =========================================================================
  // 2. 4 Metric KPI Cards Grid
  // =========================================================================

  Widget _buildKpiGrid() {
    return Row(
      children: [
        // KPI 1: Total Sales
        Expanded(
          child: _buildKpiCard(
            title: 'إجمالي المبيعات المحققة',
            value: _data.kpiTotalSalesFormatted,
            unit: 'ر.س',
            icon: Icons.payments_outlined,
            iconColor: const Color(0xFF005C55),
            iconBgColor: const Color(0xFFEFF4FF),
            badge: Container(
              padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 3),
              decoration: BoxDecoration(
                color: const Color(0xFF6CF8BB).withValues(alpha: 0.35),
                borderRadius: BorderRadius.circular(12),
              ),
              child: Row(
                mainAxisSize: MainAxisSize.min,
                children: const [
                  Icon(Icons.trending_up, size: 13, color: Color(0xFF006C49)),
                  SizedBox(width: 3),
                  Text(
                    '+14.2%',
                    style: TextStyle(fontSize: 11, fontWeight: FontWeight.bold, color: Color(0xFF006C49)),
                  ),
                ],
              ),
            ),
            subtitle: 'مقارنة بالفترة السابقة',
          ),
        ),
        const SizedBox(width: 16),

        // KPI 2: Quantity Sold
        Expanded(
          child: _buildKpiCard(
            title: 'الكمية الإجمالية المباعة',
            value: _data.kpiQuantitySoldFormatted,
            unit: 'قطعة',
            icon: Icons.shopping_bag_outlined,
            iconColor: const Color(0xFF006C49),
            iconBgColor: const Color(0xFFE8F5E9),
            badge: Container(
              padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 3),
              decoration: BoxDecoration(
                color: const Color(0xFF9CF2E8).withValues(alpha: 0.4),
                borderRadius: BorderRadius.circular(12),
              ),
              child: Row(
                mainAxisSize: MainAxisSize.min,
                children: const [
                  Icon(Icons.category, size: 13, color: Color(0xFF005C55)),
                  SizedBox(width: 3),
                  Text(
                    '18 فئة منتجات',
                    style: TextStyle(fontSize: 11, fontWeight: FontWeight.bold, color: Color(0xFF005C55)),
                  ),
                ],
              ),
            ),
            subtitle: 'تغطية نشطة بالكامل',
          ),
        ),
        const SizedBox(width: 16),

        // KPI 3: Gross Profit
        Expanded(
          child: _buildKpiCard(
            title: 'مجمل الربح التقديري',
            value: _data.kpiGrossProfitFormatted,
            unit: 'ر.س',
            icon: Icons.calculate_outlined,
            iconColor: const Color(0xFF005C55),
            iconBgColor: const Color(0xFFEFF4FF),
            badge: Container(
              padding: const EdgeInsets.symmetric(horizontal: 6, vertical: 2),
              decoration: BoxDecoration(
                color: const Color(0xFFE5EEFF),
                borderRadius: BorderRadius.circular(6),
              ),
              child: const Text(
                'تقديري',
                style: TextStyle(fontSize: 10, fontWeight: FontWeight.bold, color: Color(0xFF3E4947)),
              ),
            ),
            subtitle: 'فارق الإيرادات والتكلفة المقدرة للبضاعة',
          ),
        ),
        const SizedBox(width: 16),

        // KPI 4: Margin
        Expanded(
          child: _buildKpiCard(
            title: 'هامش مجمل الربح',
            value: _data.kpiGrossMarginFormatted,
            unit: '',
            icon: Icons.percent_outlined,
            iconColor: const Color(0xFF495167),
            iconBgColor: const Color(0xFFDAE2FD),
            badge: Container(
              padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 3),
              decoration: BoxDecoration(
                color: const Color(0xFF6CF8BB).withValues(alpha: 0.35),
                borderRadius: BorderRadius.circular(12),
              ),
              child: Row(
                mainAxisSize: MainAxisSize.min,
                children: const [
                  Icon(Icons.arrow_upward, size: 12, color: Color(0xFF006C49)),
                  SizedBox(width: 2),
                  Text(
                    '+2.1%',
                    style: TextStyle(fontSize: 11, fontWeight: FontWeight.bold, color: Color(0xFF006C49)),
                  ),
                ],
              ),
            ),
            subtitle: 'مبني على تكلفة الشراء المرفوعة بالملف',
          ),
        ),
      ],
    );
  }

  Widget _buildKpiCard({
    required String title,
    required String value,
    required String unit,
    required IconData icon,
    required Color iconColor,
    required Color iconBgColor,
    required Widget badge,
    required String subtitle,
  }) {
    return Container(
      padding: const EdgeInsets.all(20),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(16),
        border: Border.all(color: const Color(0xFFE5EEFF), width: 1),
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
              Text(
                title,
                style: const TextStyle(
                  fontSize: 12.5,
                  fontWeight: FontWeight.w600,
                  color: Color(0xFF3E4947),
                ),
              ),
              Container(
                width: 36,
                height: 36,
                decoration: BoxDecoration(
                  color: iconBgColor,
                  borderRadius: BorderRadius.circular(10),
                ),
                child: Icon(icon, size: 20, color: iconColor),
              ),
            ],
          ),
          const SizedBox(height: 12),
          Row(
            crossAxisAlignment: CrossAxisAlignment.baseline,
            textBaseline: TextBaseline.alphabetic,
            children: [
              Text(
                value,
                style: const TextStyle(
                  fontSize: 26,
                  fontWeight: FontWeight.bold,
                  color: Color(0xFF0B1C30),
                  letterSpacing: -0.5,
                ),
              ),
              if (unit.isNotEmpty) ...[
                const SizedBox(width: 4),
                Text(
                  unit,
                  style: const TextStyle(
                    fontSize: 12,
                    fontWeight: FontWeight.w600,
                    color: Color(0xFF64748B),
                  ),
                ),
              ],
            ],
          ),
          const SizedBox(height: 8),
          Row(
            children: [
              badge,
              const SizedBox(width: 8),
              Expanded(
                child: Text(
                  subtitle,
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: const TextStyle(
                    fontSize: 11,
                    color: Color(0xFF64748B),
                  ),
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }

  // =========================================================================
  // 3. Analytical Core: Sales Trends (7 cols) + Top Products (5 cols)
  // =========================================================================

  Widget _buildAnalyticalCoreSection() {
    return Row(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        // 7 cols: Sales Trend Chart
        Expanded(
          flex: 7,
          child: _buildSalesTrendCard(),
        ),
        const SizedBox(width: 20),

        // 5 cols: Top Products Performance
        Expanded(
          flex: 5,
          child: _buildTopProductsCard(),
        ),
      ],
    );
  }

  Widget _buildSalesTrendCard() {
    return Container(
      padding: const EdgeInsets.all(22),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(16),
        border: Border.all(color: const Color(0xFFE5EEFF), width: 1),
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
          // Header Row with Toggle
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Row(
                    children: [
                      const Text(
                        'اتجاه المبيعات الزمني',
                        style: TextStyle(
                          fontSize: 17,
                          fontWeight: FontWeight.bold,
                          color: Color(0xFF0B1C30),
                        ),
                      ),
                      const SizedBox(width: 8),
                      Container(
                        padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 3),
                        decoration: BoxDecoration(
                          color: const Color(0xFF6CF8BB).withValues(alpha: 0.35),
                          borderRadius: BorderRadius.circular(12),
                        ),
                        child: Row(
                          mainAxisSize: MainAxisSize.min,
                          children: const [
                            Icon(Icons.trending_up, size: 13, color: Color(0xFF006C49)),
                            SizedBox(width: 2),
                            Text(
                              'وتيرة نمو إيجابية مستمرة (+14.2%)',
                              style: TextStyle(fontSize: 11, fontWeight: FontWeight.bold, color: Color(0xFF006C49)),
                            ),
                          ],
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: 2),
                  const Text(
                    'تطور الإيرادات الشهرية خلال النصف الأول من 2024',
                    style: TextStyle(fontSize: 12, color: Color(0xFF64748B)),
                  ),
                ],
              ),

              // Period Toggle (أسبوعي, شهري, ربعي)
              Container(
                padding: const EdgeInsets.all(3),
                decoration: BoxDecoration(
                  color: const Color(0xFFEFF4FF),
                  borderRadius: BorderRadius.circular(8),
                ),
                child: Row(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    _buildPeriodBtn('weekly', 'أسبوعي'),
                    _buildPeriodBtn('monthly', 'شهري'),
                    _buildPeriodBtn('quarterly', 'ربعي'),
                  ],
                ),
              ),
            ],
          ),

          const SizedBox(height: 16),

          // Active Tooltip Pill for Peak (Matching HTML June peak)
          Container(
            padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 8),
            decoration: BoxDecoration(
              color: const Color(0xFF213145),
              borderRadius: BorderRadius.circular(10),
            ),
            child: Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                Row(
                  children: [
                    Container(width: 8, height: 8, decoration: const BoxDecoration(color: Color(0xFF6FFBBE), shape: BoxShape.circle)),
                    const SizedBox(width: 6),
                    Text(
                      _trendPeriod == 'monthly' ? 'يونيو 2024 (الذروة):' : 'الأسبوع الأخير (الذروة):',
                      style: const TextStyle(fontSize: 12, fontWeight: FontWeight.bold, color: Color(0xFF6FFBBE)),
                    ),
                    const SizedBox(width: 8),
                    Text(
                      _data.salesPeakFormatted,
                      style: const TextStyle(fontSize: 13, fontWeight: FontWeight.bold, color: Colors.white),
                    ),
                  ],
                ),
                const Text(
                  '8,920 وحدة مباعة • نمو شهري 8.0%',
                  style: TextStyle(fontSize: 11, color: Color(0xFFEAF1FF)),
                ),
              ],
            ),
          ),

          const SizedBox(height: 14),

          // Spline Curve Painter
          SizedBox(
            height: 190,
            width: double.infinity,
            child: CustomPaint(
              painter: SalesTrendPainter(isMonthly: _trendPeriod == 'monthly'),
            ),
          ),

          const SizedBox(height: 8),

          // Month Labels (RTL)
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: const [
              Text('يناير (240 ألف)', style: TextStyle(fontSize: 11, color: Color(0xFF64748B))),
              Text('فبراير (280 ألف)', style: TextStyle(fontSize: 11, color: Color(0xFF64748B))),
              Text('مارس (295 ألف)', style: TextStyle(fontSize: 11, color: Color(0xFF64748B))),
              Text('أبريل (310 ألف)', style: TextStyle(fontSize: 11, color: Color(0xFF64748B))),
              Text('مايو (345 ألف)', style: TextStyle(fontSize: 11, color: Color(0xFF64748B))),
              Text('يونيو (372.5 ألف)', style: TextStyle(fontSize: 11, fontWeight: FontWeight.bold, color: Color(0xFF005C55))),
            ],
          ),

          const SizedBox(height: 16),

          // Quick Chart Legend Bar
          Container(
            padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 10),
            decoration: BoxDecoration(
              color: const Color(0xFFEFF4FF).withValues(alpha: 0.7),
              borderRadius: BorderRadius.circular(10),
            ),
            child: Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                Row(
                  children: [
                    Row(
                      children: [
                        Container(width: 10, height: 10, decoration: BoxDecoration(color: const Color(0xFF005C55), borderRadius: BorderRadius.circular(2))),
                        const SizedBox(width: 6),
                        const Text('إيراد المبيعات الإجمالي', style: TextStyle(fontSize: 11.5, color: Color(0xFF0B1C30))),
                      ],
                    ),
                    const SizedBox(width: 16),
                    Row(
                      children: [
                        Container(width: 10, height: 10, decoration: BoxDecoration(color: const Color(0xFF006C49), borderRadius: BorderRadius.circular(2))),
                        const SizedBox(width: 6),
                        const Text('متوسط النمو الأسبوعي (+3.4%)', style: TextStyle(fontSize: 11.5, color: Color(0xFF64748B))),
                      ],
                    ),
                  ],
                ),
                InkWell(
                  onTap: () {},
                  child: Row(
                    children: const [
                      Text(
                        'تخصيص الفترات والمؤشرات',
                        style: TextStyle(fontSize: 11.5, fontWeight: FontWeight.bold, color: Color(0xFF005C55)),
                      ),
                      SizedBox(width: 4),
                      Icon(Icons.tune, size: 14, color: Color(0xFF005C55)),
                    ],
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildPeriodBtn(String key, String label) {
    final isSelected = _trendPeriod == key;
    return InkWell(
      onTap: () => setState(() => _trendPeriod = key),
      borderRadius: BorderRadius.circular(6),
      child: Container(
        padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 5),
        decoration: BoxDecoration(
          color: isSelected ? Colors.white : Colors.transparent,
          borderRadius: BorderRadius.circular(6),
          boxShadow: isSelected
              ? [BoxShadow(color: Colors.black.withValues(alpha: 0.05), blurRadius: 4)]
              : null,
        ),
        child: Text(
          label,
          style: TextStyle(
            fontSize: 11.5,
            fontWeight: isSelected ? FontWeight.bold : FontWeight.w500,
            color: isSelected ? const Color(0xFF005C55) : const Color(0xFF3E4947),
          ),
        ),
      ),
    );
  }

  Widget _buildTopProductsCard() {
    return Container(
      padding: const EdgeInsets.all(22),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(16),
        border: Border.all(color: const Color(0xFFE5EEFF), width: 1),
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
              Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: const [
                  Text(
                    'أفضل المنتجات أداءً',
                    style: TextStyle(
                      fontSize: 17,
                      fontWeight: FontWeight.bold,
                      color: Color(0xFF0B1C30),
                    ),
                  ),
                  SizedBox(height: 2),
                  Text(
                    'المنتجات الأعلى مساهمة في حجم الإيرادات',
                    style: TextStyle(fontSize: 12, color: Color(0xFF64748B)),
                  ),
                ],
              ),
              InkWell(
                onTap: () {},
                child: Row(
                  children: const [
                    Text(
                      'عرض تحليل المنتجات',
                      style: TextStyle(fontSize: 12, fontWeight: FontWeight.bold, color: Color(0xFF005C55)),
                    ),
                    SizedBox(width: 4),
                    Icon(Icons.arrow_back, size: 14, color: Color(0xFF005C55)),
                  ],
                ),
              ),
            ],
          ),

          const SizedBox(height: 18),

          // Top 4 Products matching HTML specifications
          ..._data.topPerformingProducts.take(4).map((p) {
            return Padding(
              padding: const EdgeInsets.only(bottom: 12),
              child: Container(
                padding: const EdgeInsets.all(12),
                decoration: BoxDecoration(
                  color: const Color(0xFFEFF4FF),
                  borderRadius: BorderRadius.circular(10),
                ),
                child: Column(
                  children: [
                    Row(
                      mainAxisAlignment: MainAxisAlignment.spaceBetween,
                      children: [
                        Row(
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
                            Text(
                              p.name,
                              style: const TextStyle(
                                fontSize: 13,
                                fontWeight: FontWeight.w600,
                                color: Color(0xFF0B1C30),
                              ),
                            ),
                          ],
                        ),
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
                    const SizedBox(height: 8),
                    ClipRRect(
                      borderRadius: BorderRadius.circular(6),
                      child: LinearProgressIndicator(
                        value: p.shareRatio,
                        minHeight: 6,
                        backgroundColor: const Color(0xFFE5EEFF),
                        valueColor: AlwaysStoppedAnimation<Color>(
                          p.rank == 1 ? const Color(0xFF005C55) : const Color(0xFF006C49),
                        ),
                      ),
                    ),
                    const SizedBox(height: 6),
                    Row(
                      mainAxisAlignment: MainAxisAlignment.spaceBetween,
                      children: [
                        Text('الكمية: ${p.unitsSold}', style: const TextStyle(fontSize: 11, color: Color(0xFF64748B))),
                        Text('${(p.shareRatio * 100).toInt()}% من المستهدف', style: const TextStyle(fontSize: 11, fontWeight: FontWeight.bold, color: Color(0xFF006C49))),
                      ],
                    ),
                  ],
                ),
              ),
            );
          }),

          const SizedBox(height: 6),

          // View All Products Action Button
          OutlinedButton.icon(
            onPressed: () {},
            icon: const Icon(Icons.list_alt, size: 16, color: Color(0xFF005C55)),
            label: const Text(
              'استعراض كافة المنتجات (184 منتج نشط)',
              style: TextStyle(fontSize: 12.5, fontWeight: FontWeight.bold, color: Color(0xFF0B1C30)),
            ),
            style: OutlinedButton.styleFrom(
              backgroundColor: const Color(0xFFEFF4FF),
              side: BorderSide.none,
              padding: const EdgeInsets.symmetric(vertical: 11),
              shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(10)),
            ),
          ),
        ],
      ),
    );
  }

  // =========================================================================
  // 4. Operational Grid: Inventory, Alerts, AI Insights
  // =========================================================================

  Widget _buildOperationalGridSection() {
    return Row(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        // Card 1: Inventory Overview
        Expanded(child: _buildInventoryCard()),
        const SizedBox(width: 16),

        // Card 2: Alerts Requiring Attention
        Expanded(child: _buildAlertsCard()),
        const SizedBox(width: 16),

        // Card 3: AI Recommendations
        Expanded(child: _buildAiRecommendationsCard()),
      ],
    );
  }

  Widget _buildInventoryCard() {
    return Container(
      padding: const EdgeInsets.all(20),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(16),
        border: Border.all(color: const Color(0xFFE5EEFF), width: 1),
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
              Row(
                children: const [
                  Icon(Icons.inventory_2_outlined, size: 20, color: Color(0xFF005C55)),
                  SizedBox(width: 6),
                  Text(
                    'نظرة عامة على المخزون',
                    style: TextStyle(fontSize: 15, fontWeight: FontWeight.bold, color: Color(0xFF0B1C30)),
                  ),
                ],
              ),
              Container(
                padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 3),
                decoration: BoxDecoration(
                  color: const Color(0xFF6CF8BB).withValues(alpha: 0.35),
                  borderRadius: BorderRadius.circular(12),
                ),
                child: const Text('مستقر', style: TextStyle(fontSize: 11, fontWeight: FontWeight.bold, color: Color(0xFF00714D))),
              ),
            ],
          ),
          const SizedBox(height: 4),
          const Text('الرصيد المحسوب وفقاً لأحدث البيانات المدخلة', style: TextStyle(fontSize: 11.5, color: Color(0xFF64748B))),

          const SizedBox(height: 14),

          // 3 Metric Badges
          Container(
            padding: const EdgeInsets.all(12),
            decoration: BoxDecoration(
              color: const Color(0xFFEFF4FF),
              borderRadius: BorderRadius.circular(10),
            ),
            child: Row(
              children: [
                Expanded(
                  child: Column(
                    children: const [
                      Text('342', style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold, color: Color(0xFF0B1C30))),
                      Text('إجمالي الأصناف', style: TextStyle(fontSize: 10.5, color: Color(0xFF64748B))),
                    ],
                  ),
                ),
                Container(width: 1, height: 30, color: const Color(0xFFCBD5E1)),
                Expanded(
                  child: Column(
                    children: const [
                      Text('14', style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold, color: Color(0xFFBA1A1A))),
                      Text('تحتاج مراجعة', style: TextStyle(fontSize: 10.5, color: Color(0xFF64748B))),
                    ],
                  ),
                ),
                Container(width: 1, height: 30, color: const Color(0xFFCBD5E1)),
                Expanded(
                  child: Column(
                    children: const [
                      Text('4.2x', style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold, color: Color(0xFF005C55))),
                      Text('دوران المخزون', style: TextStyle(fontSize: 10.5, color: Color(0xFF64748B))),
                    ],
                  ),
                ),
              ],
            ),
          ),

          const SizedBox(height: 14),

          // Logistics Efficiency Bar
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: const [
              Text('كفاءة التوزيع اللوجستي', style: TextStyle(fontSize: 11.5, color: Color(0xFF3E4947))),
              Text('92% ممتازة', style: TextStyle(fontSize: 11.5, fontWeight: FontWeight.bold, color: Color(0xFF006C49))),
            ],
          ),
          const SizedBox(height: 6),
          ClipRRect(
            borderRadius: BorderRadius.circular(6),
            child: const LinearProgressIndicator(
              value: 0.92,
              minHeight: 6,
              backgroundColor: Color(0xFFE5EEFF),
              valueColor: AlwaysStoppedAnimation<Color>(Color(0xFF006C49)),
            ),
          ),

          const SizedBox(height: 16),

          OutlinedButton.icon(
            onPressed: () {},
            icon: const Icon(Icons.arrow_back, size: 14, color: Color(0xFF0B1C30)),
            label: const Text('عرض تحليل المخزون المفصل', style: TextStyle(fontSize: 12, fontWeight: FontWeight.bold, color: Color(0xFF0B1C30))),
            style: OutlinedButton.styleFrom(
              backgroundColor: const Color(0xFFEFF4FF),
              side: BorderSide.none,
              padding: const EdgeInsets.symmetric(vertical: 10),
              shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(8)),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildAlertsCard() {
    return Container(
      padding: const EdgeInsets.all(20),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(16),
        border: Border.all(color: const Color(0xFFE5EEFF), width: 1),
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
              Row(
                children: const [
                  Icon(Icons.crisis_alert_outlined, size: 20, color: Color(0xFFBA1A1A)),
                  SizedBox(width: 6),
                  Text(
                    'تنبيهات تحتاج إلى انتباهك',
                    style: TextStyle(fontSize: 15, fontWeight: FontWeight.bold, color: Color(0xFF0B1C30)),
                  ),
                ],
              ),
              Container(
                padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 3),
                decoration: BoxDecoration(
                  color: const Color(0xFFFFDAD6),
                  borderRadius: BorderRadius.circular(12),
                ),
                child: const Text('2 عاجل', style: TextStyle(fontSize: 11, fontWeight: FontWeight.bold, color: Color(0xFFBA1A1A))),
              ),
            ],
          ),
          const SizedBox(height: 4),
          const Text('انحرافات حرجة تم اكتشافها بالتحليل الإحصائي', style: TextStyle(fontSize: 11.5, color: Color(0xFF64748B))),

          const SizedBox(height: 14),

          // Alert 1
          _buildAlertRow(
            icon: Icons.warning_amber_rounded,
            iconColor: const Color(0xFFBA1A1A),
            title: 'انخفاض مبيعات فئة المستحضرات العشبية',
            desc: 'تراجع بنسبة 18% آخر 4 أسابيع. يُوصى بمراجعة الأسعار والحملات الترويجية.',
          ),
          const SizedBox(height: 8),

          // Alert 2
          _buildAlertRow(
            icon: Icons.notification_important_outlined,
            iconColor: const Color(0xFF005C55),
            title: 'احتمال نفاد رصيد 3 أصناف سريعة الحركة',
            desc: 'بناءً على معدل السحب اليومي، قد ينفد المخزون خلال 12 يوماً قبل وصول الشحنة.',
          ),

          const SizedBox(height: 16),

          OutlinedButton.icon(
            onPressed: () {},
            icon: const Icon(Icons.arrow_back, size: 14, color: Color(0xFF0B1C30)),
            label: const Text('عرض تفاصيل المعالجة والإجراءات', style: TextStyle(fontSize: 12, fontWeight: FontWeight.bold, color: Color(0xFF0B1C30))),
            style: OutlinedButton.styleFrom(
              backgroundColor: const Color(0xFFEFF4FF),
              side: BorderSide.none,
              padding: const EdgeInsets.symmetric(vertical: 10),
              shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(8)),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildAlertRow({
    required IconData icon,
    required Color iconColor,
    required String title,
    required String desc,
  }) {
    return Container(
      padding: const EdgeInsets.all(10),
      decoration: BoxDecoration(
        color: const Color(0xFFEFF4FF),
        borderRadius: BorderRadius.circular(8),
      ),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Icon(icon, size: 18, color: iconColor),
          const SizedBox(width: 8),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  title,
                  style: const TextStyle(fontSize: 12, fontWeight: FontWeight.bold, color: Color(0xFF0B1C30)),
                ),
                const SizedBox(height: 2),
                Text(
                  desc,
                  style: const TextStyle(fontSize: 11, color: Color(0xFF64748B), height: 1.3),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildAiRecommendationsCard() {
    return Container(
      padding: const EdgeInsets.all(20),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(16),
        border: Border.all(color: const Color(0xFFE5EEFF), width: 1),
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
              Row(
                children: const [
                  Icon(Icons.auto_awesome, size: 20, color: Color(0xFF006C49)),
                  SizedBox(width: 6),
                  Text(
                    'التوصيات الذكية (AI Insights)',
                    style: TextStyle(fontSize: 15, fontWeight: FontWeight.bold, color: Color(0xFF0B1C30)),
                  ),
                ],
              ),
              Container(
                padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 3),
                decoration: BoxDecoration(
                  color: const Color(0xFF9CF2E8).withValues(alpha: 0.4),
                  borderRadius: BorderRadius.circular(12),
                ),
                child: const Text('محرك الذكاء', style: TextStyle(fontSize: 11, fontWeight: FontWeight.bold, color: Color(0xFF00504A))),
              ),
            ],
          ),
          const SizedBox(height: 4),
          const Text('فرص نمو وأتمتة مبرهنة بنماذج التعلم الآلي', style: TextStyle(fontSize: 11.5, color: Color(0xFF64748B))),

          const SizedBox(height: 14),

          // Rec 1
          _buildAlertRow(
            icon: Icons.recommend_outlined,
            iconColor: const Color(0xFF006C49),
            title: 'تعديل حزم العروض الترويجية المشتركة',
            desc: 'البيانات تُظهر ارتباطاً بنسبة 64% بين سيروم الهيالورونيك والغسول الرغوي؛ الجمع بينهما يرفع الإيراد 12%.',
          ),
          const SizedBox(height: 8),

          // Rec 2
          _buildAlertRow(
            icon: Icons.schedule_outlined,
            iconColor: const Color(0xFF005C55),
            title: 'إعادة جدولة طلبات التوريد للأسبوع الثالث',
            desc: 'تعديل مواعيد التوريد لتفادي تكاليف الشحن الطارئة ومواكبة ذروة الصرف الشهرية.',
          ),

          const SizedBox(height: 16),

          OutlinedButton.icon(
            onPressed: () {},
            icon: const Icon(Icons.arrow_back, size: 14, color: Color(0xFF0B1C30)),
            label: const Text('عرض التوصيات الكاملة ومحاكاتها', style: TextStyle(fontSize: 12, fontWeight: FontWeight.bold, color: Color(0xFF0B1C30))),
            style: OutlinedButton.styleFrom(
              backgroundColor: const Color(0xFFEFF4FF),
              side: BorderSide.none,
              padding: const EdgeInsets.symmetric(vertical: 10),
              shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(8)),
            ),
          ),
        ],
      ),
    );
  }

  // =========================================================================
  // 5. Data Quality & File Specifications Card
  // =========================================================================

  Widget _buildDataQualityCard() {
    return Container(
      padding: const EdgeInsets.all(22),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(16),
        border: Border.all(color: const Color(0xFFE5EEFF), width: 1),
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
              Row(
                children: const [
                  Icon(Icons.verified, size: 22, color: Color(0xFF005C55)),
                  SizedBox(width: 8),
                  Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        'جودة البيانات وسلامة الملف المرفوع',
                        style: TextStyle(fontSize: 16, fontWeight: FontWeight.bold, color: Color(0xFF0B1C30)),
                      ),
                      Text(
                        'التحقق الهيكلي والمعياري من السجلات قبل إتمام عمليات الاحتساب',
                        style: TextStyle(fontSize: 12, color: Color(0xFF64748B)),
                      ),
                    ],
                  ),
                ],
              ),
              InkWell(
                onTap: () {},
                child: Row(
                  children: const [
                    Text(
                      'عرض التقرير الفني لجودة البيانات',
                      style: TextStyle(fontSize: 12, fontWeight: FontWeight.bold, color: Color(0xFF005C55)),
                    ),
                    SizedBox(width: 4),
                    Icon(Icons.open_in_new, size: 14, color: Color(0xFF005C55)),
                  ],
                ),
              ),
            ],
          ),

          const SizedBox(height: 18),

          // 4 Metric Badges Grid
          Row(
            children: [
              Expanded(
                child: _buildQualityMetricBadge(
                  icon: Icons.check_circle_outline,
                  iconColor: const Color(0xFF006C49),
                  iconBgColor: const Color(0xFF6CF8BB).withValues(alpha: 0.4),
                  value: '14,820 سطر',
                  desc: 'أسطر سليمة (99.8%)',
                ),
              ),
              const SizedBox(width: 12),
              Expanded(
                child: _buildQualityMetricBadge(
                  icon: Icons.view_column_outlined,
                  iconColor: const Color(0xFF005C55),
                  iconBgColor: const Color(0xFFDCE9FF),
                  value: '18 عمود مكتمل',
                  desc: 'المخطط البياني متطابق',
                ),
              ),
              const SizedBox(width: 12),
              Expanded(
                child: _buildQualityMetricBadge(
                  icon: Icons.filter_alt_off_outlined,
                  iconColor: const Color(0xFF3E4947),
                  iconBgColor: const Color(0xFFDCE9FF),
                  value: '24 خلية',
                  desc: 'قيم مفقودة تم استبعادها',
                ),
              ),
              const SizedBox(width: 12),
              Expanded(
                child: _buildQualityMetricBadge(
                  icon: Icons.done_all,
                  iconColor: const Color(0xFF006C49),
                  iconBgColor: const Color(0xFF6CF8BB).withValues(alpha: 0.4),
                  value: '0 تكرار',
                  desc: 'لا توجد سجلات مكررة',
                ),
              ),
            ],
          ),

          const SizedBox(height: 16),

          // Reassurance Banner
          Container(
            padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 10),
            decoration: BoxDecoration(
              color: const Color(0xFF9CF2E8).withValues(alpha: 0.25),
              borderRadius: BorderRadius.circular(10),
            ),
            child: Row(
              children: const [
                Icon(Icons.security, size: 18, color: Color(0xFF005C55)),
                SizedBox(width: 8),
                Expanded(
                  child: Text(
                    'مؤشر الموثوقية 99.4%: لا توجد مشاكل بنيوية أو تشوهات تؤثر على دقة وموثوقية النتائج المعروضة في هذا التقرير.',
                    style: TextStyle(fontSize: 12, fontWeight: FontWeight.w600, color: Color(0xFF00504A)),
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildQualityMetricBadge({
    required IconData icon,
    required Color iconColor,
    required Color iconBgColor,
    required String value,
    required String desc,
  }) {
    return Container(
      padding: const EdgeInsets.all(12),
      decoration: BoxDecoration(
        color: const Color(0xFFEFF4FF),
        borderRadius: BorderRadius.circular(10),
      ),
      child: Row(
        children: [
          Container(
            width: 36,
            height: 36,
            decoration: BoxDecoration(
              color: iconBgColor,
              borderRadius: BorderRadius.circular(8),
            ),
            child: Icon(icon, size: 18, color: iconColor),
          ),
          const SizedBox(width: 10),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  value,
                  style: const TextStyle(fontSize: 13, fontWeight: FontWeight.bold, color: Color(0xFF0B1C30)),
                ),
                Text(
                  desc,
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: const TextStyle(fontSize: 10.5, color: Color(0xFF64748B)),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  // =========================================================================
  // 6. The 18 Dashboard Charts Gallery (from HTML 2)
  // =========================================================================

  Widget _buildGallerySection() {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        // Showcase Intro Banner (Matching HTML 2)
        Container(
          padding: const EdgeInsets.all(26),
          decoration: BoxDecoration(
            color: Colors.white,
            borderRadius: BorderRadius.circular(16),
            border: Border.all(color: const Color(0xFFE5EEFF), width: 1),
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
                  Row(
                    children: [
                      Container(
                        padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
                        decoration: BoxDecoration(
                          color: const Color(0xFFDCE9FF),
                          borderRadius: BorderRadius.circular(20),
                        ),
                        child: Row(
                          mainAxisSize: MainAxisSize.min,
                          children: [
                            Container(width: 6, height: 6, decoration: const BoxDecoration(color: Color(0xFF006C49), shape: BoxShape.circle)),
                            const SizedBox(width: 5),
                            const Text(
                              'معرض الأنماط التفاعلية v2.4',
                              style: TextStyle(fontSize: 11, fontWeight: FontWeight.bold, color: Color(0xFF005C55)),
                            ),
                          ],
                        ),
                      ),
                      const SizedBox(width: 8),
                      Container(
                        padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
                        decoration: BoxDecoration(
                          color: const Color(0xFFEFF4FF),
                          borderRadius: BorderRadius.circular(20),
                        ),
                        child: const Text(
                          '18 نموذجاً بصرياً لبيانات الملف الحقيقية',
                          style: TextStyle(fontSize: 11, color: Color(0xFF3E4947)),
                        ),
                      ),
                    ],
                  ),
                  Row(
                    children: [
                      OutlinedButton.icon(
                        onPressed: () {
                          Clipboard.setData(const ClipboardData(text: 'Primary: #005C55, Secondary: #006C49, Surface: #F8F9FF'));
                          ScaffoldMessenger.of(context).showSnackBar(
                            const SnackBar(content: Text('تم نسخ نسق الألوان للحافظة'), backgroundColor: Color(0xFF006C49)),
                          );
                        },
                        icon: const Icon(Icons.palette_outlined, size: 16, color: Color(0xFF0B1C30)),
                        label: const Text('نسخ نسق الألوان', style: TextStyle(fontSize: 12, fontWeight: FontWeight.bold, color: Color(0xFF0B1C30))),
                        style: OutlinedButton.styleFrom(
                          backgroundColor: const Color(0xFFEFF4FF),
                          side: BorderSide.none,
                          padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 10),
                          shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(8)),
                        ),
                      ),
                      const SizedBox(width: 8),
                      ElevatedButton.icon(
                        onPressed: () {
                          PdfReportService.showDashboardReportPreview(
                            context,
                            fileName: _data.fileName,
                            chartData: _data,
                            result: widget.result,
                            reportTitle: 'التقرير البصري لمعرض الرسوم البيانية',
                          );
                        },
                        icon: const Icon(Icons.download_for_offline_outlined, size: 16, color: Colors.white),
                        label: const Text('تصدير دليل الأنماط (PDF)', style: TextStyle(fontSize: 12, fontWeight: FontWeight.bold, color: Colors.white)),
                        style: ElevatedButton.styleFrom(
                          backgroundColor: const Color(0xFF0F766E),
                          padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 10),
                          shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(8)),
                        ),
                      ),
                    ],
                  ),
                ],
              ),
              const SizedBox(height: 12),
              const Text(
                'معرض الرسوم البيانية التفاعلية',
                style: TextStyle(fontSize: 24, fontWeight: FontWeight.bold, color: Color(0xFF0B1C30)),
              ),
              const SizedBox(height: 4),
              const Text(
                'مقارنة الأنماط البصرية لاختيار أفضل طرق عرض البيانات للقرارات الاستثمارية والتشغيلية',
                style: TextStyle(fontSize: 13.5, color: Color(0xFF3E4947), fontWeight: FontWeight.w500),
              ),

              const SizedBox(height: 18),

              // Quick Filter Tabs (Matching HTML 2)
              SingleChildScrollView(
                scrollDirection: Axis.horizontal,
                child: Row(
                  children: [
                    _buildGalleryFilterTab('all', 'الكل', count: '18'),
                    _buildGalleryFilterTab('group-a', 'الرسوم الزمنية', count: '3'),
                    _buildGalleryFilterTab('group-b', 'المقارنة والترتيب', count: '5'),
                    _buildGalleryFilterTab('group-c', 'التوزيع والمساهمة', count: '4'),
                    _buildGalleryFilterTab('group-d', 'العلاقات والتوزيعات', count: '4'),
                    _buildGalleryFilterTab('group-e', 'التحليلات المتقدمة', count: '2'),
                  ],
                ),
              ),
            ],
          ),
        ),

        const SizedBox(height: 20),

        // Render Groups
        if (_activeGalleryFilter == 'all' || _activeGalleryFilter == 'group-a') ...[
          _buildGroupHeader('المجموعة أ: الرسوم الزمنية (Time-Series)', Icons.timeline, '3 نماذج معيارية', 'قياس التقلبات والاستمرارية الزمنية لدعم الرصد اللحظي والتنبؤ الدوري'),
          const SizedBox(height: 12),
          _buildGroupAGrid(),
          const SizedBox(height: 24),
        ],

        if (_activeGalleryFilter == 'all' || _activeGalleryFilter == 'group-b') ...[
          _buildGroupHeader('المجموعة ب: المقارنة والترتيب (Category Comparison)', Icons.bar_chart, '5 نماذج معيارية', 'تقييم تفوق القطاعات والمنتجات والموازنة بين الفترات المالية بدقة متناهية'),
          const SizedBox(height: 12),
          _buildGroupBGrid(),
          const SizedBox(height: 24),
        ],

        if (_activeGalleryFilter == 'all' || _activeGalleryFilter == 'group-c') ...[
          _buildGroupHeader('المجموعة ج: التوزيع والمساهمة (Composition & Contribution)', Icons.pie_chart, '4 نماذج معيارية', 'تفكيك المحصلات الكلية وتحديد مصادر الربحية وقنوات التحصيل الرئيسية'),
          const SizedBox(height: 12),
          _buildGroupCGrid(),
          const SizedBox(height: 24),
        ],

        if (_activeGalleryFilter == 'all' || _activeGalleryFilter == 'group-d') ...[
          _buildGroupHeader('المجموعة د: العلاقات والتوزيعات (Relationship & Distribution)', Icons.scatter_plot, '4 نماذج معيارية', 'اكتشاف الترابط بين المتغيرات ورصد القيم الشاذة وكثافات الشراء الدورية'),
          const SizedBox(height: 12),
          _buildGroupDGrid(),
          const SizedBox(height: 24),
        ],

        if (_activeGalleryFilter == 'all' || _activeGalleryFilter == 'group-e') ...[
          _buildGroupHeader('المجموعة هـ: التحليلات المتقدمة (Advanced Analytics)', Icons.insights, 'نموذجان متقدمان', 'النماذج الاستراتيجية المتقدمة لقياس الأهداف المؤسسية وحصر المنتجات الأكثر تأثيراً'),
          const SizedBox(height: 12),
          _buildGroupEGrid(),
        ],
      ],
    );
  }

  Widget _buildGalleryFilterTab(String id, String label, {String? count}) {
    final isSelected = _activeGalleryFilter == id;
    return Padding(
      padding: const EdgeInsets.only(left: 8),
      child: InkWell(
        onTap: () => setState(() => _activeGalleryFilter = id),
        borderRadius: BorderRadius.circular(10),
        child: Container(
          padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 8),
          decoration: BoxDecoration(
            color: isSelected ? const Color(0xFF005C55) : const Color(0xFFEFF4FF),
            borderRadius: BorderRadius.circular(10),
            boxShadow: isSelected ? [BoxShadow(color: Colors.black.withValues(alpha: 0.08), blurRadius: 4)] : null,
          ),
          child: Row(
            mainAxisSize: MainAxisSize.min,
            children: [
              Text(
                label,
                style: TextStyle(
                  fontSize: 12.5,
                  fontWeight: isSelected ? FontWeight.bold : FontWeight.w600,
                  color: isSelected ? Colors.white : const Color(0xFF3E4947),
                ),
              ),
              if (count != null) ...[
                const SizedBox(width: 6),
                Container(
                  padding: const EdgeInsets.symmetric(horizontal: 6, vertical: 1),
                  decoration: BoxDecoration(
                    color: isSelected ? Colors.white.withValues(alpha: 0.25) : const Color(0xFFDCE9FF),
                    borderRadius: BorderRadius.circular(8),
                  ),
                  child: Text(
                    count,
                    style: TextStyle(
                      fontSize: 10,
                      fontWeight: FontWeight.bold,
                      color: isSelected ? Colors.white : const Color(0xFF005C55),
                    ),
                  ),
                ),
              ],
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildGroupHeader(String title, IconData icon, String countTag, String desc) {
    return Row(
      mainAxisAlignment: MainAxisAlignment.spaceBetween,
      children: [
        Row(
          children: [
            Container(
              width: 36,
              height: 36,
              decoration: BoxDecoration(
                color: const Color(0xFF005C55).withValues(alpha: 0.1),
                borderRadius: BorderRadius.circular(10),
              ),
              child: Icon(icon, size: 20, color: const Color(0xFF005C55)),
            ),
            const SizedBox(width: 10),
            Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  title,
                  style: const TextStyle(fontSize: 16, fontWeight: FontWeight.bold, color: Color(0xFF0B1C30)),
                ),
                Text(desc, style: const TextStyle(fontSize: 11.5, color: Color(0xFF64748B))),
              ],
            ),
          ],
        ),
        Container(
          padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
          decoration: BoxDecoration(
            color: const Color(0xFFE5EEFF),
            borderRadius: BorderRadius.circular(12),
          ),
          child: Text(countTag, style: const TextStyle(fontSize: 11, fontWeight: FontWeight.bold, color: Color(0xFF005C55))),
        ),
      ],
    );
  }

  // Group A (3 columns)
  Widget _buildGroupAGrid() {
    return Row(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Expanded(child: _buildCard01LineChart()),
        const SizedBox(width: 16),
        Expanded(child: _buildCard02AreaChart()),
        const SizedBox(width: 16),
        Expanded(child: _buildCard03CombinedChart()),
      ],
    );
  }

  // Group B (5 charts: Row of 3 + Row of 2)
  Widget _buildGroupBGrid() {
    return Column(
      children: [
        Row(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Expanded(child: _buildCard04VerticalBarChart()),
            const SizedBox(width: 16),
            Expanded(child: _buildCard05HorizontalBarChart()),
            const SizedBox(width: 16),
            Expanded(child: _buildCard06GroupedBarChart()),
          ],
        ),
        const SizedBox(height: 16),
        Row(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Expanded(child: _buildCard07StackedBarChart()),
            const SizedBox(width: 16),
            Expanded(child: _buildCard08Stacked100BarChart()),
            const SizedBox(width: 16),
            const Expanded(child: SizedBox.shrink()),
          ],
        ),
      ],
    );
  }

  // Group C (4 columns)
  Widget _buildGroupCGrid() {
    return Row(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Expanded(child: _buildCard09DonutChart()),
        const SizedBox(width: 16),
        Expanded(child: _buildCard10PieChart()),
        const SizedBox(width: 16),
        Expanded(child: _buildCard11Treemap()),
        const SizedBox(width: 16),
        Expanded(child: _buildCard12WaterfallChart()),
      ],
    );
  }

  // Group D (4 columns)
  Widget _buildGroupDGrid() {
    return Row(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Expanded(child: _buildCard13ScatterPlot()),
        const SizedBox(width: 16),
        Expanded(child: _buildCard14Histogram()),
        const SizedBox(width: 16),
        Expanded(child: _buildCard15BoxPlot()),
        const SizedBox(width: 16),
        Expanded(child: _buildCard16Heatmap()),
      ],
    );
  }

  // Group E (2 columns)
  Widget _buildGroupEGrid() {
    return Row(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Expanded(child: _buildCard17ParetoChart()),
        const SizedBox(width: 16),
        Expanded(child: _buildCard18BulletChart()),
      ],
    );
  }

  // =========================================================================
  // CARD BUILDERS (Shared Card Container)
  // =========================================================================

  Widget _buildCardBase({
    required String categoryTag,
    required String title,
    required String subtitle,
    Widget? trailing,
    required Widget content,
    required String footerText,
    String actionText = 'معاينة تفصيلية ←',
  }) {
    return Container(
      padding: const EdgeInsets.all(18),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(16),
        border: Border.all(color: const Color(0xFFE5EEFF), width: 1),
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
          // Header
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Text(
                categoryTag,
                style: const TextStyle(fontSize: 11, fontWeight: FontWeight.bold, color: Color(0xFF005C55)),
              ),
              ?trailing,
            ],
          ),
          const SizedBox(height: 4),
          Text(
            title,
            maxLines: 1,
            overflow: TextOverflow.ellipsis,
            style: const TextStyle(fontSize: 14.5, fontWeight: FontWeight.bold, color: Color(0xFF0B1C30)),
          ),
          const SizedBox(height: 2),
          Text(
            subtitle,
            maxLines: 1,
            overflow: TextOverflow.ellipsis,
            style: const TextStyle(fontSize: 11, color: Color(0xFF64748B)),
          ),
          const SizedBox(height: 12),

          // Chart Canvas
          Container(
            height: 175,
            padding: const EdgeInsets.all(10),
            decoration: BoxDecoration(
              color: const Color(0xFFEFF4FF).withValues(alpha: 0.5),
              borderRadius: BorderRadius.circular(12),
            ),
            child: content,
          ),

          const SizedBox(height: 12),

          // Footer Row
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Flexible(
                child: Text(
                  footerText,
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: const TextStyle(fontSize: 10.5, color: Color(0xFF64748B)),
                ),
              ),
              const SizedBox(width: 6),
              InkWell(
                onTap: () {},
                child: Text(
                  actionText,
                  style: const TextStyle(fontSize: 11, fontWeight: FontWeight.bold, color: Color(0xFF005C55)),
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }

  // --- 01. Line Chart ---
  Widget _buildCard01LineChart() {
    return _buildCardBase(
      categoryTag: 'مخطط خطي مستمر',
      title: 'اتجاه المبيعات عبر الأيام',
      subtitle: 'تتبع التغيرات في المبيعات مع خط اتجاه دقيق.',
      trailing: Container(
        padding: const EdgeInsets.symmetric(horizontal: 6, vertical: 2),
        decoration: BoxDecoration(
          color: const Color(0xFF6CF8BB).withValues(alpha: 0.4),
          borderRadius: BorderRadius.circular(8),
        ),
        child: const Text('+8.4% نمو أسبوعي', style: TextStyle(fontSize: 10, fontWeight: FontWeight.bold, color: Color(0xFF006C49))),
      ),
      content: Column(
        children: [
          Expanded(
            child: CustomPaint(
              size: Size.infinite,
              painter: LineChartPainter(
                normPoints: _data.linePoints,
                peakIdx: _data.peakIndex,
                peakTooltip: _data.peakTooltipText,
              ),
            ),
          ),
          const SizedBox(height: 6),
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: _data.lineXLabels.map((l) => Text(l, style: const TextStyle(fontSize: 9.5, color: Color(0xFF64748B)))).toList(),
          ),
        ],
      ),
      footerText: 'المعدل اليومي: 41,800 ر.س',
    );
  }

  // --- 02. Area Chart ---
  Widget _buildCard02AreaChart() {
    return _buildCardBase(
      categoryTag: 'مساحي انسيابي',
      title: 'حجم المبيعات التراكمي عبر الزمن',
      subtitle: 'توضيح زخم وحجم الإيرادات عبر الأشهر.',
      trailing: Container(
        padding: const EdgeInsets.symmetric(horizontal: 6, vertical: 2),
        decoration: BoxDecoration(color: const Color(0xFFE5EEFF), borderRadius: BorderRadius.circular(8)),
        child: const Text('نصف سنوي (H1)', style: TextStyle(fontSize: 10, fontWeight: FontWeight.bold, color: Color(0xFF005C55))),
      ),
      content: Column(
        children: [
          Expanded(
            child: CustomPaint(
              size: Size.infinite,
              painter: AreaChartPainter(normPoints: _data.linePoints),
            ),
          ),
          const SizedBox(height: 6),
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: const [
              Text('يناير', style: TextStyle(fontSize: 9.5, color: Color(0xFF64748B))),
              Text('فبراير', style: TextStyle(fontSize: 9.5, color: Color(0xFF64748B))),
              Text('مارس', style: TextStyle(fontSize: 9.5, color: Color(0xFF64748B))),
              Text('أبريل', style: TextStyle(fontSize: 9.5, color: Color(0xFF64748B))),
              Text('مايو', style: TextStyle(fontSize: 9.5, color: Color(0xFF005C55), fontWeight: FontWeight.bold)),
              Text('يونيو', style: TextStyle(fontSize: 9.5, color: Color(0xFF64748B))),
            ],
          ),
        ],
      ),
      footerText: 'إجمالي القيمة التراكمية: 1.89M ر.س',
    );
  }

  // --- 03. Combined Chart ---
  Widget _buildCard03CombinedChart() {
    return _buildCardBase(
      categoryTag: 'مختلط بمحورين (Dual-Axis)',
      title: 'المبيعات وهامش الربح التقديري',
      subtitle: 'مقارنة المبيعات (أعمدة) مع هامش الربح (خط).',
      trailing: Container(
        padding: const EdgeInsets.symmetric(horizontal: 6, vertical: 2),
        decoration: BoxDecoration(color: const Color(0xFFE5EEFF), borderRadius: BorderRadius.circular(8)),
        child: const Text('أرباع سنوية', style: TextStyle(fontSize: 10, fontWeight: FontWeight.bold, color: Color(0xFF005C55))),
      ),
      content: Column(
        children: [
          Expanded(
            child: CustomPaint(
              size: Size.infinite,
              painter: CombinedChartPainter(
                barHeights: [0.55, 0.78, 0.68, 0.94],
                margins: [0.285, 0.312, 0.290, 0.334],
                badge: '33.4%',
              ),
            ),
          ),
          const SizedBox(height: 6),
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: const [
              Text('الربع الأول', style: TextStyle(fontSize: 9.5, color: Color(0xFF64748B))),
              Text('الربع الثاني', style: TextStyle(fontSize: 9.5, color: Color(0xFF64748B))),
              Text('الربع الثالث', style: TextStyle(fontSize: 9.5, color: Color(0xFF64748B))),
              Text('الربع الرابع', style: TextStyle(fontSize: 9.5, fontWeight: FontWeight.bold, color: Color(0xFF005C55))),
            ],
          ),
        ],
      ),
      footerText: 'حجم الإيراد (عمود) • نسبة الهامش (خط)',
    );
  }

  // --- 04. Vertical Bar Chart ---
  Widget _buildCard04VerticalBarChart() {
    final bars = [
      {'name': 'إلكترونيات', 'h': 0.85, 'val': '485k'},
      {'name': 'ملحقات', 'h': 0.65, 'val': '340k'},
      {'name': 'منزلية', 'h': 0.50, 'val': '270k'},
      {'name': 'إكسسوار', 'h': 0.35, 'val': '195k'},
      {'name': 'شاشات', 'h': 0.22, 'val': '120k'},
    ];
    return _buildCardBase(
      categoryTag: 'أعمدة عمودية منفصلة',
      title: 'مقارنة المبيعات حسب الفئة',
      subtitle: 'مقارنة المبيعات بين فئات المنتجات المستقلة.',
      content: Row(
        crossAxisAlignment: CrossAxisAlignment.end,
        mainAxisAlignment: MainAxisAlignment.spaceAround,
        children: bars.map((b) {
          final hFactor = b['h'] as double;
          return Column(
            mainAxisAlignment: MainAxisAlignment.end,
            children: [
              Text(b['val'] as String, style: const TextStyle(fontSize: 9, fontWeight: FontWeight.bold, color: Color(0xFF005C55))),
              const SizedBox(height: 3),
              Container(
                width: 24,
                height: 110 * hFactor,
                decoration: BoxDecoration(
                  color: const Color(0xFF005C55).withValues(alpha: 0.4 + (hFactor * 0.6)),
                  borderRadius: BorderRadius.circular(4),
                ),
              ),
              const SizedBox(height: 4),
              Text(b['name'] as String, style: const TextStyle(fontSize: 9, color: Color(0xFF64748B))),
            ],
          );
        }).toList(),
      ),
      footerText: 'الريادة: إلكترونيات (34%)',
    );
  }

  // --- 05. Horizontal Bar Chart ---
  Widget _buildCard05HorizontalBarChart() {
    final items = [
      {'title': 'سيروم الهيالورونيك 50 مل', 'val': '312,400 ر.س', 'pct': 0.95},
      {'title': 'كريم الترطيب الفائق', 'val': '245,800 ر.س', 'pct': 0.78},
      {'title': 'شاشة ألعاب 27 بوصة', 'val': '189,200 ر.س', 'pct': 0.60},
      {'title': 'لوحة مفاتيح ميكانيكية', 'val': '134,150 ر.س', 'pct': 0.44},
    ];
    return _buildCardBase(
      categoryTag: 'أعمدة أفقية ذات تصنيف',
      title: 'أفضل 5 منتجات مبيعاً',
      subtitle: 'ترتيب تنازلي حسب إجمالي الإيرادات.',
      content: Column(
        mainAxisAlignment: MainAxisAlignment.spaceEvenly,
        children: items.map((it) {
          return Column(
            children: [
              Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  Flexible(child: Text(it['title'] as String, overflow: TextOverflow.ellipsis, style: const TextStyle(fontSize: 10.5, fontWeight: FontWeight.w600, color: Color(0xFF0B1C30)))),
                  Text(it['val'] as String, style: const TextStyle(fontSize: 10.5, fontWeight: FontWeight.bold, color: Color(0xFF005C55))),
                ],
              ),
              const SizedBox(height: 3),
              ClipRRect(
                borderRadius: BorderRadius.circular(4),
                child: LinearProgressIndicator(
                  value: it['pct'] as double,
                  minHeight: 5,
                  backgroundColor: const Color(0xFFE5EEFF),
                  valueColor: const AlwaysStoppedAnimation<Color>(Color(0xFF005C55)),
                ),
              ),
            ],
          );
        }).toList(),
      ),
      footerText: 'الترتيب حسب حجم السيولة المحققة',
    );
  }

  // --- 06. Grouped Bar Chart ---
  Widget _buildCard06GroupedBarChart() {
    final groups = [
      {'name': 'الشرقي', 'y24': 0.85, 'y23': 0.60},
      {'name': 'المركزي', 'y24': 0.95, 'y23': 0.75},
      {'name': 'الغربي', 'y24': 0.70, 'y23': 0.65},
      {'name': 'الشمالي', 'y24': 0.80, 'y23': 0.45},
    ];
    return _buildCardBase(
      categoryTag: 'أعمدة مجمعة للمقارنة السنوية',
      title: 'المبيعات (2023 مقابل 2024)',
      subtitle: 'مقارنة إنجاز الفروع بالعام السابق.',
      content: Row(
        crossAxisAlignment: CrossAxisAlignment.end,
        mainAxisAlignment: MainAxisAlignment.spaceAround,
        children: groups.map((g) {
          return Column(
            mainAxisAlignment: MainAxisAlignment.end,
            children: [
              Row(
                crossAxisAlignment: CrossAxisAlignment.end,
                children: [
                  Container(width: 14, height: 110 * (g['y24'] as double), decoration: BoxDecoration(color: const Color(0xFF005C55), borderRadius: BorderRadius.circular(3))),
                  const SizedBox(width: 3),
                  Container(width: 14, height: 110 * (g['y23'] as double), decoration: BoxDecoration(color: const Color(0xFF616980).withValues(alpha: 0.6), borderRadius: BorderRadius.circular(3))),
                ],
              ),
              const SizedBox(height: 4),
              Text(g['name'] as String, style: const TextStyle(fontSize: 9.5, color: Color(0xFF64748B))),
            ],
          );
        }).toList(),
      ),
      footerText: '2024 الحالي (أخضر) • 2023 السابق (رمادي)',
    );
  }

  // --- 07. Stacked Bar Chart ---
  Widget _buildCard07StackedBarChart() {
    final quarters = [
      {'name': 'الربع 1', 'h1': 40.0, 'h2': 30.0, 'h3': 25.0},
      {'name': 'الربع 2', 'h1': 50.0, 'h2': 35.0, 'h3': 30.0},
      {'name': 'الربع 3', 'h1': 45.0, 'h2': 35.0, 'h3': 25.0},
      {'name': 'الربع 4', 'h1': 60.0, 'h2': 40.0, 'h3': 25.0},
    ];
    return _buildCardBase(
      categoryTag: 'أعمدة مكدسة تراكمية',
      title: 'مكونات المبيعات حسب الربع',
      subtitle: 'توزيع القنوات ضمن إجمالي الربع.',
      content: Row(
        crossAxisAlignment: CrossAxisAlignment.end,
        mainAxisAlignment: MainAxisAlignment.spaceAround,
        children: quarters.map((q) {
          return Column(
            mainAxisAlignment: MainAxisAlignment.end,
            children: [
              Container(width: 26, height: q['h3'] as double, decoration: const BoxDecoration(color: Color(0xFF6CF8BB), borderRadius: BorderRadius.vertical(top: Radius.circular(3)))),
              Container(width: 26, height: q['h2'] as double, color: const Color(0xFF006C49)),
              Container(width: 26, height: q['h1'] as double, decoration: const BoxDecoration(color: Color(0xFF005C55), borderRadius: BorderRadius.vertical(bottom: Radius.circular(3)))),
              const SizedBox(height: 4),
              Text(q['name'] as String, style: const TextStyle(fontSize: 9.5, color: Color(0xFF64748B))),
            ],
          );
        }).toList(),
      ),
      footerText: 'إلكتروني • فروع • جملة',
    );
  }

  // --- 08. 100% Stacked Bar Chart ---
  Widget _buildCard08Stacked100BarChart() {
    final months = [
      {'name': 'يناير', 'f1': 0.35, 'f2': 0.40, 'f3': 0.25},
      {'name': 'فبراير', 'f1': 0.30, 'f2': 0.45, 'f3': 0.25},
      {'name': 'مارس', 'f1': 0.40, 'f2': 0.35, 'f3': 0.25},
      {'name': 'أبريل', 'f1': 0.25, 'f2': 0.45, 'f3': 0.30},
    ];
    return _buildCardBase(
      categoryTag: 'أعمدة نسبية (100%)',
      title: 'النسب المئوية لمكونات المبيعات',
      subtitle: 'الحصة النسبية للقنوات بمعيار موحد.',
      content: Row(
        crossAxisAlignment: CrossAxisAlignment.end,
        mainAxisAlignment: MainAxisAlignment.spaceAround,
        children: months.map((m) {
          const totalH = 120.0;
          return Column(
            mainAxisAlignment: MainAxisAlignment.end,
            children: [
              Container(width: 26, height: totalH * (m['f3'] as double), decoration: const BoxDecoration(color: Color(0xFF6CF8BB), borderRadius: BorderRadius.vertical(top: Radius.circular(3)))),
              Container(width: 26, height: totalH * (m['f2'] as double), color: const Color(0xFF006C49)),
              Container(width: 26, height: totalH * (m['f1'] as double), decoration: const BoxDecoration(color: Color(0xFF005C55), borderRadius: BorderRadius.vertical(bottom: Radius.circular(3)))),
              const SizedBox(height: 4),
              Text(m['name'] as String, style: const TextStyle(fontSize: 9.5, color: Color(0xFF64748B))),
            ],
          );
        }).toList(),
      ),
      footerText: 'المقياس التناسبي: 0% إلى 100%',
    );
  }

  // --- 09. Donut Chart ---
  Widget _buildCard09DonutChart() {
    return _buildCardBase(
      categoryTag: 'مخطط حلقي (Donut)',
      title: 'توزيع المبيعات حسب طريقة الدفع',
      subtitle: 'قنوات السداد الإلكتروني والتقسيط.',
      content: Row(
        children: [
          SizedBox(
            width: 100,
            height: 100,
            child: Stack(
              alignment: Alignment.center,
              children: [
                CustomPaint(
                  size: const Size(100, 100),
                  painter: DonutChartPainter(segments: _data.donutSegments),
                ),
                Column(
                  mainAxisSize: MainAxisSize.min,
                  children: const [
                    Text('1.84M', style: TextStyle(fontSize: 12, fontWeight: FontWeight.bold, color: Color(0xFF0B1C30))),
                    Text('ر.س', style: TextStyle(fontSize: 8, color: Color(0xFF64748B))),
                  ],
                ),
              ],
            ),
          ),
          const SizedBox(width: 10),
          Expanded(
            child: Column(
              mainAxisAlignment: MainAxisAlignment.center,
              children: _data.donutSegments.take(3).map((s) {
                return Padding(
                  padding: const EdgeInsets.only(bottom: 4),
                  child: Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      Row(
                        children: [
                          Container(width: 7, height: 7, decoration: BoxDecoration(color: s.color, shape: BoxShape.circle)),
                          const SizedBox(width: 4),
                          Text(s.label, style: const TextStyle(fontSize: 9.5, color: Color(0xFF0B1C30))),
                        ],
                      ),
                      Text(s.amount, style: const TextStyle(fontSize: 9.5, fontWeight: FontWeight.bold, color: Color(0xFF0B1C30))),
                    ],
                  ),
                );
              }).toList(),
            ),
          ),
        ],
      ),
      footerText: 'مدى 48% • فيزا 32% • Apple Pay 14%',
    );
  }

  // --- 10. Pie Chart ---
  Widget _buildCard10PieChart() {
    return _buildCardBase(
      categoryTag: 'مخطط دائري كلاسيكي',
      title: 'نسب المبيعات حسب الفئات',
      subtitle: 'الحصص السوقية للقطاعات الرئيسية.',
      content: Row(
        children: [
          SizedBox(
            width: 95,
            height: 95,
            child: CustomPaint(
              size: const Size(95, 95),
              painter: PieChartPainter(segments: _data.pieSegments),
            ),
          ),
          const SizedBox(width: 12),
          Expanded(
            child: Column(
              mainAxisAlignment: MainAxisAlignment.center,
              children: _data.pieSegments.take(3).map((s) {
                return Padding(
                  padding: const EdgeInsets.only(bottom: 4),
                  child: Row(
                    children: [
                      Container(width: 8, height: 8, decoration: BoxDecoration(color: s.color, borderRadius: BorderRadius.circular(2))),
                      const SizedBox(width: 6),
                      Expanded(child: Text(s.label, overflow: TextOverflow.ellipsis, style: const TextStyle(fontSize: 10, fontWeight: FontWeight.w600, color: Color(0xFF0B1C30)))),
                    ],
                  ),
                );
              }).toList(),
            ),
          ),
        ],
      ),
      footerText: 'عناية 40% • إلكترونيات 30% • منزل 20%',
    );
  }

  // --- 11. Treemap ---
  Widget _buildCard11Treemap() {
    return _buildCardBase(
      categoryTag: 'خريطة الشجرة (Treemap)',
      title: 'مساهمة الفئات والمنتجات',
      subtitle: 'كتل تتناسب مساحتها طردياً مع السيولة.',
      content: Row(
        children: [
          // Block 1 (55%)
          Expanded(
            flex: 55,
            child: Container(
              margin: const EdgeInsets.all(2),
              padding: const EdgeInsets.all(8),
              decoration: BoxDecoration(color: const Color(0xFF005C55), borderRadius: BorderRadius.circular(6)),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: const [
                  Text('العناية والجمال', style: TextStyle(color: Colors.white, fontSize: 11, fontWeight: FontWeight.bold)),
                  Text('780k ر.س (42.3%)', style: TextStyle(color: Color(0xFFA3FAEF), fontSize: 9.5)),
                ],
              ),
            ),
          ),
          // Block 2 & 3
          Expanded(
            flex: 45,
            child: Column(
              children: [
                Expanded(
                  child: Container(
                    margin: const EdgeInsets.all(2),
                    padding: const EdgeInsets.all(6),
                    decoration: BoxDecoration(color: const Color(0xFF006C49), borderRadius: BorderRadius.circular(6)),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      mainAxisAlignment: MainAxisAlignment.center,
                      children: const [
                        Text('أجهزة ذكية', style: TextStyle(color: Colors.white, fontSize: 10, fontWeight: FontWeight.bold)),
                        Text('420k ر.س (22.8%)', style: TextStyle(color: Colors.white70, fontSize: 8.5)),
                      ],
                    ),
                  ),
                ),
                Expanded(
                  child: Container(
                    margin: const EdgeInsets.all(2),
                    padding: const EdgeInsets.all(6),
                    decoration: BoxDecoration(color: const Color(0xFF616980), borderRadius: BorderRadius.circular(6)),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      mainAxisAlignment: MainAxisAlignment.center,
                      children: const [
                        Text('ملحقات (12%)', style: TextStyle(color: Colors.white, fontSize: 9.5, fontWeight: FontWeight.bold)),
                        Text('210k ر.س', style: TextStyle(color: Colors.white70, fontSize: 8.5)),
                      ],
                    ),
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
      footerText: 'هيكل هرمي متعدد المستويات',
    );
  }

  // --- 12. Waterfall Chart ---
  Widget _buildCard12WaterfallChart() {
    return _buildCardBase(
      categoryTag: 'مخطط الشلال (Waterfall)',
      title: 'من الإيرادات لمجمل الربح',
      subtitle: 'تتبع الخصومات والتكاليف حتى الصافي.',
      content: Row(
        crossAxisAlignment: CrossAxisAlignment.end,
        mainAxisAlignment: MainAxisAlignment.spaceAround,
        children: [
          _buildWaterfallCol('المبيعات', '+1.84M', 110, const Color(0xFF006C49)),
          _buildWaterfallCol('التكلفة', '-1.19M', 75, const Color(0xFFBA1A1A), bottomOffset: 35),
          _buildWaterfallCol('خصومات', '-110k', 15, const Color(0xFFBA1A1A), bottomOffset: 20),
          _buildWaterfallCol('مجمل الربح', '534k', 28, const Color(0xFF005C55), isBold: true),
        ],
      ),
      footerText: 'هامش الإنجاز الصافي: 29.0%',
    );
  }

  Widget _buildWaterfallCol(String label, String val, double h, Color col, {double bottomOffset = 0, bool isBold = false}) {
    return Column(
      mainAxisAlignment: MainAxisAlignment.end,
      children: [
        Text(val, style: TextStyle(fontSize: 8.5, fontWeight: FontWeight.bold, color: col)),
        const SizedBox(height: 2),
        Container(
          margin: EdgeInsets.only(bottom: bottomOffset),
          width: 22,
          height: h,
          decoration: BoxDecoration(color: col, borderRadius: BorderRadius.circular(3)),
        ),
        const SizedBox(height: 2),
        Text(label, style: TextStyle(fontSize: 8.5, fontWeight: isBold ? FontWeight.bold : FontWeight.normal, color: const Color(0xFF64748B))),
      ],
    );
  }

  // --- 13. Scatter Plot ---
  Widget _buildCard13ScatterPlot() {
    return _buildCardBase(
      categoryTag: 'مخطط الانتشار (Scatter Plot)',
      title: 'السعر مقابل الكمية المباعة',
      subtitle: 'مرونة الطلب وتأثير الأسعار.',
      content: CustomPaint(
        size: Size.infinite,
        painter: ScatterPlotPainter(
          points: const [
            Offset(45, 25), Offset(58, 35), Offset(70, 45), Offset(85, 50),
            Offset(110, 70), Offset(130, 80), Offset(160, 95), Offset(190, 100),
            Offset(220, 110), Offset(245, 118),
          ],
        ),
      ),
      footerText: 'معامل الارتباط (R): -0.78',
    );
  }

  // --- 14. Histogram ---
  Widget _buildCard14Histogram() {
    final bins = [
      {'range': '0-100', 'h': 35.0},
      {'range': '100-250', 'h': 75.0},
      {'range': '250-500', 'h': 105.0},
      {'range': '500-1k', 'h': 65.0},
      {'range': '+1,000', 'h': 25.0},
    ];
    return _buildCardBase(
      categoryTag: 'مدرج تكراري (Histogram)',
      title: 'توزيع قيم الفواتير الشرائية',
      subtitle: 'تكرار أوامر الشراء حسب الفئات السعرية.',
      content: Row(
        crossAxisAlignment: CrossAxisAlignment.end,
        mainAxisAlignment: MainAxisAlignment.spaceAround,
        children: bins.map((b) {
          return Column(
            mainAxisAlignment: MainAxisAlignment.end,
            children: [
              Container(
                width: 22,
                height: b['h'] as double,
                decoration: const BoxDecoration(
                  color: Color(0xFF005C55),
                  borderRadius: BorderRadius.vertical(top: Radius.circular(3)),
                ),
              ),
              const SizedBox(height: 3),
              Text(b['range'] as String, style: const TextStyle(fontSize: 8.5, color: Color(0xFF64748B))),
            ],
          );
        }).toList(),
      ),
      footerText: 'متوسط السلة: 342.5 ر.س',
    );
  }

  // --- 15. Box Plot ---
  Widget _buildCard15BoxPlot() {
    return _buildCardBase(
      categoryTag: 'مخطط الصندوق (Box Plot)',
      title: 'توزيع الأسعار واكتشاف الشواذ',
      subtitle: 'الوسيط، النطاق الربيعي والنقاط المتطرفة.',
      content: CustomPaint(
        size: Size.infinite,
        painter: BoxPlotPainter(
          whiskerStart: 45,
          whiskerEnd: 240,
          boxStart: 85,
          boxWidth: 90,
          medianPos: 120,
          outliers: const [265, 280],
          boxColor: const Color(0xFF005C55),
        ),
      ),
      footerText: 'خط الوسيط • رصد الشواذ (2)',
    );
  }

  // --- 16. Heatmap ---
  Widget _buildCard16Heatmap() {
    return _buildCardBase(
      categoryTag: 'مصفوفة الكثافة (Heatmap)',
      title: 'ذروة المبيعات باليوم والساعة',
      subtitle: 'الفترات الأكثر نشاطاً لدعم الحملات.',
      content: Column(
        children: [
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: const [
              Text('سبت', style: TextStyle(fontSize: 8, color: Color(0xFF64748B))),
              Text('أحد', style: TextStyle(fontSize: 8, color: Color(0xFF64748B))),
              Text('اثنين', style: TextStyle(fontSize: 8, color: Color(0xFF64748B))),
              Text('ثلاثاء', style: TextStyle(fontSize: 8, color: Color(0xFF64748B))),
              Text('أربعاء', style: TextStyle(fontSize: 8, color: Color(0xFF64748B))),
              Text('خميس', style: TextStyle(fontSize: 8, color: Color(0xFF64748B))),
              Text('جمعة', style: TextStyle(fontSize: 8, fontWeight: FontWeight.bold, color: Color(0xFF005C55))),
            ],
          ),
          const SizedBox(height: 6),
          Expanded(
            child: GridView.count(
              crossAxisCount: 7,
              mainAxisSpacing: 3,
              crossAxisSpacing: 3,
              physics: const NeverScrollableScrollPhysics(),
              children: List.generate(28, (idx) {
                final opacities = [0.1, 0.2, 0.3, 0.4, 0.5, 0.7, 0.9, 0.2, 0.4, 0.6, 0.8, 1.0];
                final alpha = opacities[idx % opacities.length];
                return Container(
                  decoration: BoxDecoration(
                    color: const Color(0xFF005C55).withValues(alpha: alpha),
                    borderRadius: BorderRadius.circular(2),
                  ),
                );
              }),
            ),
          ),
        ],
      ),
      footerText: 'الذروة: مساء الخميس والجمعة',
    );
  }

  // --- 17. Pareto Chart ---
  Widget _buildCard17ParetoChart() {
    return _buildCardBase(
      categoryTag: 'مخطط باريتو (قاعدة 80/20)',
      title: 'مخطط باريتو (Pareto): مساهمة المنتجات التراكمية',
      subtitle: 'ترتيب تنازلي مصحوباً بمنحنى النسبة التراكمية وعتبة 80%.',
      trailing: Container(
        padding: const EdgeInsets.symmetric(horizontal: 6, vertical: 2),
        decoration: BoxDecoration(
          color: const Color(0xFF6CF8BB).withValues(alpha: 0.35),
          borderRadius: BorderRadius.circular(8),
        ),
        child: const Text('20% يولد 80% من العائد', style: TextStyle(fontSize: 10, fontWeight: FontWeight.bold, color: Color(0xFF006C49))),
      ),
      content: CustomPaint(
        size: Size.infinite,
        painter: ParetoChartPainter(items: _data.paretoItems),
      ),
      footerText: 'الإيراد الفردي (أعمدة) • التراكمي المئوي (خط)',
    );
  }

  // --- 18. Bullet Chart ---
  Widget _buildCard18BulletChart() {
    return _buildCardBase(
      categoryTag: 'مؤشر نقطي مقارن (Bullet Chart)',
      title: 'مبيعات الفئات مقابل الهدف المخطط',
      subtitle: 'الإنجاز الفعلي مع الخط المرجعي المستهدف.',
      trailing: Container(
        padding: const EdgeInsets.symmetric(horizontal: 6, vertical: 2),
        decoration: BoxDecoration(color: const Color(0xFFE5EEFF), borderRadius: BorderRadius.circular(8)),
        child: const Text('مؤشرات KPI', style: TextStyle(fontSize: 10, fontWeight: FontWeight.bold, color: Color(0xFF005C55))),
      ),
      content: Column(
        mainAxisAlignment: MainAxisAlignment.spaceEvenly,
        children: [
          _buildBulletBar('الإلكترونيات', 0.86, 0.80, '108%'),
          _buildBulletBar('ملحقات الحاسوب', 0.68, 0.72, '94%'),
          _buildBulletBar('مستلزمات المنزل', 0.52, 0.70, '75%'),
        ],
      ),
      footerText: 'الفعلي الحالي • المستهدف المخطط (أحمر)',
    );
  }

  Widget _buildBulletBar(String label, double actual, double target, String pct) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Row(
          mainAxisAlignment: MainAxisAlignment.spaceBetween,
          children: [
            Text(label, style: const TextStyle(fontSize: 10.5, fontWeight: FontWeight.bold, color: Color(0xFF0B1C30))),
            Text('إنجاز $pct', style: const TextStyle(fontSize: 10, fontWeight: FontWeight.bold, color: Color(0xFF006C49))),
          ],
        ),
        const SizedBox(height: 3),
        Stack(
          alignment: Alignment.centerRight,
          children: [
            Container(height: 12, decoration: BoxDecoration(color: const Color(0xFFDCE9FF), borderRadius: BorderRadius.circular(3))),
            FractionallySizedBox(
              widthFactor: actual,
              child: Container(height: 12, decoration: BoxDecoration(color: const Color(0xFF005C55), borderRadius: BorderRadius.circular(3))),
            ),
            Positioned(
              right: target * 220,
              top: 0,
              bottom: 0,
              child: Container(width: 3, color: const Color(0xFFBA1A1A)),
            ),
          ],
        ),
      ],
    );
  }

  // =========================================================================
  // 7. Bottom Navigation & Action Bar
  // =========================================================================

  Widget _buildBottomActionBar() {
    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(16),
        border: Border.all(color: const Color(0xFFE5EEFF), width: 1),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withValues(alpha: 0.03),
            blurRadius: 8,
            offset: const Offset(0, 2),
          ),
        ],
      ),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: [
          Row(
            children: [
              OutlinedButton.icon(
                onPressed: widget.onUploadNewFile,
                icon: const Icon(Icons.folder_open_outlined, size: 17, color: Color(0xFF0B1C30)),
                label: const Text('العودة إلى ملفات الرفع', style: TextStyle(fontSize: 12.5, fontWeight: FontWeight.bold, color: Color(0xFF0B1C30))),
                style: OutlinedButton.styleFrom(
                  backgroundColor: const Color(0xFFEFF4FF),
                  side: BorderSide.none,
                  padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
                  shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(10)),
                ),
              ),
              const SizedBox(width: 10),
              OutlinedButton.icon(
                onPressed: () {
                  PdfReportService.showDashboardReportPreview(
                    context,
                    fileName: _data.fileName,
                    chartData: _data,
                    result: widget.result,
                  );
                },
                icon: const Icon(Icons.print_outlined, size: 17, color: Color(0xFF0B1C30)),
                label: const Text('طباعة وحفظ التقرير (PDF)', style: TextStyle(fontSize: 12.5, fontWeight: FontWeight.bold, color: Color(0xFF0B1C30))),
                style: OutlinedButton.styleFrom(
                  backgroundColor: const Color(0xFFEFF4FF),
                  side: BorderSide.none,
                  padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
                  shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(10)),
                ),
              ),
            ],
          ),
          ElevatedButton.icon(
            onPressed: widget.onUploadNewFile,
            icon: const Icon(Icons.play_circle_outline, size: 18, color: Colors.white),
            label: const Text('بدء سيناريو تحليل جديد', style: TextStyle(fontSize: 13, fontWeight: FontWeight.bold, color: Colors.white)),
            style: ElevatedButton.styleFrom(
              backgroundColor: const Color(0xFF005C55),
              elevation: 1,
              padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 12),
              shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(10)),
            ),
          ),
        ],
      ),
    );
  }

  // =========================================================================
  // 8. Web Footer
  // =========================================================================

  Widget _buildWebFooter() {
    return Container(
      padding: const EdgeInsets.symmetric(vertical: 14),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: [
          const Text(
            '© 2025 StockMind AI. جميع الحقوق محفوظة لذكاء الأعمال والتحليلات المالية المتقدمة.',
            style: TextStyle(fontSize: 11.5, color: Color(0xFF64748B)),
          ),
          Row(
            children: const [
              Icon(Icons.verified_user, size: 14, color: Color(0xFF006C49)),
              SizedBox(width: 4),
              Text('معتمد وممتثل لضوابط أمن البيانات المالية', style: TextStyle(fontSize: 11, fontWeight: FontWeight.bold, color: Color(0xFF006C49))),
              SizedBox(width: 14),
              Text('سياسة الخصوصية', style: TextStyle(fontSize: 11, color: Color(0xFF64748B))),
              SizedBox(width: 14),
              Text('شروط الخدمة', style: TextStyle(fontSize: 11, color: Color(0xFF64748B))),
            ],
          ),
        ],
      ),
    );
  }
}
