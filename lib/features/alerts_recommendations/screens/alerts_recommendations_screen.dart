import 'package:flutter/material.dart';
import '../../analysis/widgets/stockmind_logo_icon.dart';
import '../widgets/alerts_recommendations_content.dart';
import '../../smart_analyst/screens/smart_analyst_screen.dart';

/// Full screen for Alerts & Recommendations ("التنبيهات والتوصيات الذكية")
/// Converted faithfully and cleanly from the provided HTML/Tailwind web dashboard.
class AlertsRecommendationsScreen extends StatefulWidget {
  final String fileName;
  final String analysisDate;
  final bool isEmbedded;
  final VoidCallback? onBackToDashboard;
  final ValueChanged<String>? onNavSelected;

  const AlertsRecommendationsScreen({
    super.key,
    this.fileName = 'sales_data.xlsx',
    this.analysisDate = '30 يونيو 2024 • 11:45 ص',
    this.isEmbedded = false,
    this.onBackToDashboard,
    this.onNavSelected,
  });

  @override
  State<AlertsRecommendationsScreen> createState() =>
      _AlertsRecommendationsScreenState();
}

class _AlertsRecommendationsScreenState
    extends State<AlertsRecommendationsScreen> {
  String _activeNavId = 'alerts-and-recommendations';
  final TextEditingController _topSearchController = TextEditingController();

  @override
  void dispose() {
    _topSearchController.dispose();
    super.dispose();
  }

  void _showNotification(String msg) {
    if (!mounted) return;
    ScaffoldMessenger.of(context)
      ..hideCurrentSnackBar()
      ..showSnackBar(
        SnackBar(
          content: Text(msg),
          behavior: SnackBarBehavior.floating,
          shape:
              RoundedRectangleBorder(borderRadius: BorderRadius.circular(10)),
          backgroundColor: const Color(0xFF005C55),
        ),
      );
  }

  @override
  Widget build(BuildContext context) {
    if (widget.isEmbedded) {
      return Directionality(
        textDirection: TextDirection.rtl,
        child: Material(
          color: Colors.transparent,
          child: AlertsRecommendationsContent(
            fileName: widget.fileName,
            analysisDate: widget.analysisDate,
            onExportPdf: () => _showNotification('جاري تصدير ملف PDF...'),
            onExportExcel: () => _showNotification('جاري تصدير تقرير إكسل...'),
            onExportCsv: () => _showNotification('جاري تنزيل ملف CSV...'),
            onNavigateToProduct: (sku) {
              widget.onNavSelected?.call('products-and-categories');
            },
          ),
        ),
      );
    }

    return Directionality(
      textDirection: TextDirection.rtl,
      child: Scaffold(
        backgroundColor: const Color(0xFFF8F9FF),
        body: _buildWebDesktopLayout(),
      ),
    );
  }

  // ========================================================
  // DESKTOP LAYOUT (Sidebar + Top Navbar + Alerts Content)
  // ========================================================
  Widget _buildWebDesktopLayout() {
    return Row(
      children: [
        // 1. Right Navigation Sidebar (280px)
        _buildSidebar(),

        // 2. Main Content Area with Header
        Expanded(
          child: Column(
            children: [
              _buildTopHeader(),
              Expanded(
                child: AlertsRecommendationsContent(
                  fileName: widget.fileName,
                  analysisDate: widget.analysisDate,
                  onExportPdf: () => _showNotification('جاري تصدير تقرير PDF...'),
                  onExportExcel: () =>
                      _showNotification('جاري تصدير تقرير إكسل...'),
                  onExportCsv: () =>
                      _showNotification('جاري تنزيل سجل CSV...'),
                  onNavigateToProduct: (sku) {
                    widget.onNavSelected?.call('products-and-categories');
                  },
                ),
              ),
            ],
          ),
        ),
      ],
    );
  }

  // Top Header Bar
  Widget _buildTopHeader() {
    return Container(
      height: 64,
      padding: const EdgeInsets.symmetric(horizontal: 24),
      decoration: BoxDecoration(
        color: Colors.white.withValues(alpha: 0.9),
        border: const Border(
          bottom: BorderSide(color: Color(0xFFE5EEFF), width: 1),
        ),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withValues(alpha: 0.02),
            blurRadius: 8,
            offset: const Offset(0, 2),
          ),
        ],
      ),
      child: LayoutBuilder(
        builder: (context, headerConstraints) {
          final isCompact = headerConstraints.maxWidth < 700;
          return Row(
            children: [
              // Search input
              Expanded(
                child: Container(
                  height: 40,
                  decoration: BoxDecoration(
                    color: const Color(0xFFF8F9FF),
                    borderRadius: BorderRadius.circular(12),
                    border: Border.all(color: const Color(0xFFE5EEFF)),
                  ),
                  child: TextField(
                    controller: _topSearchController,
                    style: const TextStyle(fontSize: 12),
                    decoration: const InputDecoration(
                      hintText: 'بحث في مؤشرات المخزون والمبيعات والتنبيهات...',
                      hintStyle: TextStyle(
                        fontSize: 11.5,
                        color: Color(0xFF6E7977),
                      ),
                      prefixIcon: Icon(
                        Icons.search_rounded,
                        size: 18,
                        color: Color(0xFF6E7977),
                      ),
                      border: InputBorder.none,
                      contentPadding: EdgeInsets.symmetric(vertical: 10),
                    ),
                  ),
                ),
              ),
              if (!isCompact) ...[
                const SizedBox(width: 12),
                Container(
                  padding:
                      const EdgeInsets.symmetric(horizontal: 10, vertical: 6),
                  decoration: BoxDecoration(
                    color: const Color(0xFFEFF4FF),
                    borderRadius: BorderRadius.circular(8),
                  ),
                  child: Row(
                    children: [
                      const Icon(
                        Icons.description_outlined,
                        size: 14,
                        color: Color(0xFF006C49),
                      ),
                      const SizedBox(width: 6),
                      Text(
                        widget.fileName,
                        style: const TextStyle(
                          fontSize: 11,
                          fontWeight: FontWeight.w600,
                          color: Color(0xFF3E4947),
                        ),
                      ),
                    ],
                  ),
                ),
              ],
              const SizedBox(width: 12),

          // Actions
          FittedBox(
            fit: BoxFit.scaleDown,
            child: Row(
              mainAxisSize: MainAxisSize.min,
              children: [
                OutlinedButton.icon(
                  onPressed: () => _showNotification('تصدير PDF'),
                  icon: const Icon(Icons.ios_share_rounded, size: 16),
                  label: const Text(
                    'تصدير PDF',
                    style: TextStyle(fontSize: 11.5, fontWeight: FontWeight.bold),
                  ),
                  style: OutlinedButton.styleFrom(
                    backgroundColor: Colors.white,
                    foregroundColor: const Color(0xFF0B1C30),
                    side: const BorderSide(color: Color(0xFFE5EEFF)),
                    padding: const EdgeInsets.symmetric(
                        horizontal: 12, vertical: 10),
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(10),
                    ),
                  ),
                ),
                const SizedBox(width: 8),
                ElevatedButton.icon(
                  onPressed: () => _showNotification('تصدير تقرير إكسل'),
                  icon: const Icon(Icons.download_rounded, size: 16, color: Colors.white),
                  label: const Text(
                    'تصدير تقرير إكسل',
                    style: TextStyle(
                      fontSize: 11.5,
                      fontWeight: FontWeight.bold,
                      color: Colors.white,
                    ),
                  ),
                  style: ElevatedButton.styleFrom(
                    backgroundColor: const Color(0xFF005C55),
                    elevation: 0,
                    padding: const EdgeInsets.symmetric(
                        horizontal: 14, vertical: 10),
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(10),
                    ),
                  ),
                ),
                const SizedBox(width: 8),

                // Notification bell with badge 3
                Stack(
                  clipBehavior: Clip.none,
                  children: [
                    IconButton(
                      onPressed: () => _showNotification('لديك 3 تنبيهات حرجة'),
                      icon: const Icon(
                        Icons.notifications_outlined,
                        size: 22,
                        color: Color(0xFF3E4947),
                      ),
                    ),
                    Positioned(
                      top: 6,
                      left: 6,
                      child: Container(
                        width: 17,
                        height: 17,
                        alignment: Alignment.center,
                        decoration: const BoxDecoration(
                          color: Color(0xFFBA1A1A),
                          shape: BoxShape.circle,
                        ),
                        child: const Text(
                          '3',
                          style: TextStyle(
                            fontSize: 9.5,
                            fontWeight: FontWeight.bold,
                            color: Colors.white,
                          ),
                        ),
                      ),
                    ),
                  ],
                ),
                const SizedBox(width: 8),

                // User Info
                Row(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    Container(
                      width: 32,
                      height: 32,
                      decoration: const BoxDecoration(
                        color: Color(0xFF005C55),
                        shape: BoxShape.circle,
                      ),
                      child: const Icon(
                        Icons.person_rounded,
                        size: 18,
                        color: Colors.white,
                      ),
                    ),
                    const SizedBox(width: 8),
                    Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      mainAxisAlignment: MainAxisAlignment.center,
                      children: const [
                        Text(
                          'د. طارق السعدي',
                          style: TextStyle(
                            fontSize: 11.5,
                            fontWeight: FontWeight.bold,
                            color: Color(0xFF0B1C30),
                          ),
                        ),
                        Text(
                          'مدير النظام والمخزون',
                          style: TextStyle(
                            fontSize: 10,
                            color: Color(0xFF6E7977),
                          ),
                        ),
                      ],
                    ),
                  ],
                ),
              ],
            ),
          ),
        ],
      );
    },
  ),
);
  }

  // Sidebar
  Widget _buildSidebar() {
    final navItems = [
      {
        'id': 'analytics-dashboard',
        'title': 'لوحة التحليل',
        'icon': Icons.dashboard_outlined,
        'badge': null,
      },
      {
        'id': 'sales-analysis',
        'title': 'تحليل المبيعات',
        'icon': Icons.trending_up_rounded,
        'badge': null,
      },
      {
        'id': 'products-and-categories',
        'title': 'المنتجات والفئات',
        'icon': Icons.category_outlined,
        'badge': null,
      },
      {
        'id': 'inventory-analysis',
        'title': 'تحليل المخزون',
        'icon': Icons.inventory_2_outlined,
        'badge': null,
      },
      {
        'id': 'alerts-and-recommendations',
        'title': 'التنبيهات والتوصيات',
        'icon': Icons.notifications_active_outlined,
        'badge': '3',
      },
      {
        'id': 'ai-market-analyst',
        'title': 'المحلل الذكي',
        'icon': Icons.psychology_rounded,
        'badge': 'AI PRO',
      },
      {
        'id': 'data-quality',
        'title': 'جودة البيانات',
        'icon': Icons.verified_outlined,
        'badge': null,
      },
      {
        'id': 'analysis-history',
        'title': 'سجل التحليلات',
        'icon': Icons.manage_history_rounded,
        'badge': null,
      },
      {
        'id': 'settings',
        'title': 'الإعدادات',
        'icon': Icons.settings_outlined,
        'badge': null,
      },
    ];

    return Container(
      width: 270,
      decoration: const BoxDecoration(
        color: Colors.white,
        border: Border(
          left: BorderSide(color: Color(0xFFE5EEFF), width: 1),
        ),
      ),
      child: Column(
        children: [
          // Logo & Version
          Container(
            height: 64,
            padding: const EdgeInsets.symmetric(horizontal: 18),
            child: Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                Expanded(
                  child: Row(
                    children: const [
                      StockMindLogoIcon(size: 34, borderRadius: 8),
                      SizedBox(width: 10),
                      Flexible(
                        child: Text(
                          'StockMind AI',
                          maxLines: 1,
                          overflow: TextOverflow.ellipsis,
                          style: TextStyle(
                            fontSize: 16,
                            fontWeight: FontWeight.bold,
                            color: Color(0xFF005C55),
                          ),
                        ),
                      ),
                    ],
                  ),
                ),
                const SizedBox(width: 6),
                Container(
                  padding:
                      const EdgeInsets.symmetric(horizontal: 8, vertical: 2),
                  decoration: BoxDecoration(
                    color: const Color(0xFF6CF8BB),
                    borderRadius: BorderRadius.circular(12),
                  ),
                  child: const Text(
                    'v2.4',
                    style: TextStyle(
                      fontSize: 10,
                      fontWeight: FontWeight.bold,
                      color: Color(0xFF00714D),
                    ),
                  ),
                ),
              ],
            ),
          ),

          // Current Data Source Box
          Padding(
            padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 6),
            child: Container(
              padding: const EdgeInsets.all(10),
              decoration: BoxDecoration(
                color: const Color(0xFFEFF4FF),
                borderRadius: BorderRadius.circular(12),
              ),
              child: Row(
                children: [
                  const Icon(
                    Icons.dataset_outlined,
                    size: 18,
                    color: Color(0xFF005C55),
                  ),
                  const SizedBox(width: 8),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        const Text(
                          'مصدر البيانات الحالي',
                          style: TextStyle(
                            fontSize: 10,
                            color: Color(0xFF6E7977),
                            fontWeight: FontWeight.w500,
                          ),
                        ),
                        Text(
                          widget.fileName,
                          maxLines: 1,
                          overflow: TextOverflow.ellipsis,
                          style: const TextStyle(
                            fontSize: 11,
                            fontWeight: FontWeight.bold,
                            color: Color(0xFF0B1C30),
                          ),
                        ),
                      ],
                    ),
                  ),
                  Container(
                    width: 7,
                    height: 7,
                    decoration: const BoxDecoration(
                      shape: BoxShape.circle,
                      color: Color(0xFF006C49),
                    ),
                  ),
                ],
              ),
            ),
          ),

          // Navigation Links
          Expanded(
            child: ListView(
              padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
              children: [
                for (final item in navItems)
                  _buildSidebarNavItem(
                    id: item['id'] as String,
                    title: item['title'] as String,
                    icon: item['icon'] as IconData,
                    badge: item['badge'] as String?,
                    isActive: _activeNavId == item['id'],
                  ),
              ],
            ),
          ),

          // User Footer
          Container(
            padding: const EdgeInsets.all(14),
            decoration: const BoxDecoration(
              border: Border(
                top: BorderSide(color: Color(0xFFEFF4FF), width: 1),
              ),
            ),
            child: Container(
              padding: const EdgeInsets.all(10),
              decoration: BoxDecoration(
                color: const Color(0xFFEFF4FF),
                borderRadius: BorderRadius.circular(12),
              ),
              child: Row(
                children: [
                  Container(
                    width: 32,
                    height: 32,
                    decoration: const BoxDecoration(
                      color: Color(0xFF005C55),
                      shape: BoxShape.circle,
                    ),
                    child: const Icon(
                      Icons.person_rounded,
                      size: 18,
                      color: Colors.white,
                    ),
                  ),
                  const SizedBox(width: 8),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: const [
                        Text(
                          'د. طارق السعدي',
                          style: TextStyle(
                            fontSize: 11,
                            fontWeight: FontWeight.bold,
                            color: Color(0xFF0B1C30),
                          ),
                        ),
                        Text(
                          'خبير الاستراتيجيات',
                          style: TextStyle(
                            fontSize: 10,
                            color: Color(0xFF6E7977),
                          ),
                        ),
                      ],
                    ),
                  ),
                  IconButton(
                    onPressed: () {
                      if (widget.onBackToDashboard != null) {
                        widget.onBackToDashboard!();
                      } else {
                        Navigator.of(context).maybePop();
                      }
                    },
                    icon: const Icon(Icons.logout_rounded, size: 17),
                    color: const Color(0xFF6E7977),
                    tooltip: 'العودة',
                  ),
                ],
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildSidebarNavItem({
    required String id,
    required String title,
    required IconData icon,
    String? badge,
    required bool isActive,
  }) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 4),
      child: InkWell(
        onTap: () {
          setState(() => _activeNavId = id);
          if (id != 'alerts-and-recommendations') {
            widget.onNavSelected?.call(id);
            if (id == 'analytics-dashboard' && widget.onBackToDashboard != null) {
              widget.onBackToDashboard!();
            } else if (id == 'ai-market-analyst') {
              Navigator.of(context).push(
                MaterialPageRoute(
                  builder: (ctx) => SmartAnalystScreen(
                    fileName: widget.fileName,
                    onBackToDashboard: () => Navigator.of(ctx).pop(),
                  ),
                ),
              );
            }
          }
        },
        borderRadius: BorderRadius.circular(12),
        child: Container(
          padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 10),
          decoration: BoxDecoration(
            color: isActive ? const Color(0xFF0F766E) : Colors.transparent,
            borderRadius: BorderRadius.circular(12),
          ),
          child: Row(
            children: [
              Icon(
                icon,
                size: 19,
                color: isActive ? const Color(0xFFA3FAEF) : const Color(0xFF3E4947),
              ),
              const SizedBox(width: 10),
              Expanded(
                child: Text(
                  title,
                  style: TextStyle(
                    fontSize: 12,
                    fontWeight: isActive ? FontWeight.bold : FontWeight.w500,
                    color: isActive ? const Color(0xFFA3FAEF) : const Color(0xFF0B1C30),
                  ),
                ),
              ),
              if (badge != null)
                Container(
                  padding:
                      const EdgeInsets.symmetric(horizontal: 7, vertical: 2),
                  decoration: BoxDecoration(
                    color: const Color(0xFFBA1A1A),
                    borderRadius: BorderRadius.circular(10),
                  ),
                  child: Text(
                    badge,
                    style: const TextStyle(
                      fontSize: 10,
                      fontWeight: FontWeight.bold,
                      color: Colors.white,
                    ),
                  ),
                ),
            ],
          ),
        ),
      ),
    );
  }

}
