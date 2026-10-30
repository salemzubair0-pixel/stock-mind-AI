import 'package:flutter/material.dart';
import '../../analysis/widgets/stockmind_logo_icon.dart';
import '../widgets/smart_analyst_content.dart';
import '../widgets/smart_analyst_theme.dart';
import '../../alerts_recommendations/screens/alerts_recommendations_screen.dart';

/// Full screen implementation for the Smart Analyst ("المحلل الذكي")
/// Converted faithfully from the provided HTML/Tailwind web dashboard.
class SmartAnalystScreen extends StatefulWidget {
  final String fileName;
  final bool isEmbedded;
  final VoidCallback? onBackToDashboard;
  final ValueChanged<String>? onNavSelected;

  const SmartAnalystScreen({
    super.key,
    this.fileName = 'مبيعات_سبتمبر.xlsx',
    this.isEmbedded = false,
    this.onBackToDashboard,
    this.onNavSelected,
  });

  @override
  State<SmartAnalystScreen> createState() => _SmartAnalystScreenState();
}

class _SmartAnalystScreenState extends State<SmartAnalystScreen> {
  String _activeNavId = 'ai-market-analyst';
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
          backgroundColor: SmartAnalystTheme.primary,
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
          child: SmartAnalystContent(
            fileName: widget.fileName,
            onBackToDashboard: widget.onBackToDashboard,
          ),
        ),
      );
    }

    return Directionality(
      textDirection: TextDirection.rtl,
      child: Scaffold(
        backgroundColor: SmartAnalystTheme.background,
        body: _buildWebDesktopLayout(),
      ),
    );
  }

  // =========================================================================
  // Desktop Layout (Main Sidebar + Top Header + 3-Column Content)
  // =========================================================================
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
                child: SmartAnalystContent(
                  fileName: widget.fileName,
                  onBackToDashboard: widget.onBackToDashboard,
                ),
              ),
            ],
          ),
        ),
      ],
    );
  }

  // =========================================================================
  // Top Header Bar
  // =========================================================================
  Widget _buildTopHeader() {
    return Container(
      height: 64,
      padding: const EdgeInsets.symmetric(horizontal: 24),
      decoration: BoxDecoration(
        color: SmartAnalystTheme.surfaceContainerLowest.withValues(alpha: 0.95),
        border: const Border(
          bottom: BorderSide(
              color: SmartAnalystTheme.surfaceContainer, width: 1),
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
        builder: (context, constraints) {
          final isNarrow = constraints.maxWidth < 680;
          return Row(
            children: [
              // Breadcrumbs
              Row(
                children: [
                  const Icon(
                    Icons.home_outlined,
                    size: 19,
                    color: SmartAnalystTheme.primary,
                  ),
                  const SizedBox(width: 6),
                  const Text(
                    'الرئيسية',
                    style: TextStyle(
                      fontSize: 13,
                      color: SmartAnalystTheme.onSurfaceVariant,
                    ),
                  ),
                  const SizedBox(width: 6),
                  const Icon(
                    Icons.chevron_left,
                    size: 16,
                    color: SmartAnalystTheme.outlineVariant,
                  ),
                  const SizedBox(width: 6),
                  const Text(
                    'المحلل الذكي',
                    style: TextStyle(
                      fontSize: 13,
                      fontWeight: FontWeight.bold,
                      color: SmartAnalystTheme.primary,
                    ),
                  ),
                  const SizedBox(width: 8),
                  Container(
                    padding:
                        const EdgeInsets.symmetric(horizontal: 6, vertical: 2),
                    decoration: BoxDecoration(
                      color: SmartAnalystTheme.surfaceContainerHigh,
                      borderRadius: BorderRadius.circular(4),
                    ),
                    child: const Text(
                      'v2.4',
                      style: TextStyle(
                        fontSize: 10,
                        fontWeight: FontWeight.w600,
                        color: SmartAnalystTheme.onSurfaceVariant,
                      ),
                    ),
                  ),
                ],
              ),
              const SizedBox(width: 16),

              // Search Field (Adaptive for compact desktop viewports)
              if (!isNarrow)
                Expanded(
                  child: Container(
                    height: 40,
                    decoration: BoxDecoration(
                      color: SmartAnalystTheme.surfaceContainerLow,
                      borderRadius: BorderRadius.circular(10),
                    ),
                    child: TextField(
                      controller: _topSearchController,
                      style: const TextStyle(fontSize: 12),
                      decoration: const InputDecoration(
                        hintText:
                            'البحث في التوقعات، الأسهم، والمؤشرات التحليلية...',
                        hintStyle: TextStyle(
                          fontSize: 11.5,
                          color: SmartAnalystTheme.outline,
                        ),
                        prefixIcon: Icon(
                          Icons.search,
                          size: 18,
                          color: SmartAnalystTheme.outline,
                        ),
                        border: InputBorder.none,
                        contentPadding: EdgeInsets.symmetric(vertical: 10),
                      ),
                    ),
                  ),
                )
              else
                const Spacer(),
              const SizedBox(width: 16),

              // Right Header Actions
          Row(
            children: [
              // System active badge
              Container(
                padding:
                    const EdgeInsets.symmetric(horizontal: 10, vertical: 6),
                decoration: BoxDecoration(
                  color: SmartAnalystTheme.surfaceContainerLow,
                  borderRadius: BorderRadius.circular(8),
                ),
                child: Row(
                  children: [
                    Container(
                      width: 7,
                      height: 7,
                      decoration: const BoxDecoration(
                        color: SmartAnalystTheme.secondary,
                        shape: BoxShape.circle,
                      ),
                    ),
                    const SizedBox(width: 6),
                    const Text(
                      'النظام: نشط',
                      style: TextStyle(
                        fontSize: 11,
                        fontWeight: FontWeight.bold,
                        color: SmartAnalystTheme.onSurface,
                      ),
                    ),
                  ],
                ),
              ),
              const SizedBox(width: 10),

              // Export Button
              InkWell(
                onTap: () => _showNotification('جاري تجهيز تقرير التصدير الشامل...'),
                borderRadius: BorderRadius.circular(8),
                child: Container(
                  padding:
                      const EdgeInsets.symmetric(horizontal: 10, vertical: 6),
                  decoration: BoxDecoration(
                    color: SmartAnalystTheme.surfaceContainerLow,
                    borderRadius: BorderRadius.circular(8),
                  ),
                  child: Row(
                    children: const [
                      Icon(Icons.cloud_download_outlined,
                          size: 16, color: SmartAnalystTheme.onSurface),
                      SizedBox(width: 5),
                      Text(
                        'تصدير',
                        style: TextStyle(
                          fontSize: 11.5,
                          fontWeight: FontWeight.w600,
                          color: SmartAnalystTheme.onSurface,
                        ),
                      ),
                    ],
                  ),
                ),
              ),
              const SizedBox(width: 10),

              // Notification button with badge
              Stack(
                children: [
                  IconButton(
                    icon: const Icon(Icons.notifications_none_rounded,
                        size: 21),
                    color: SmartAnalystTheme.onSurfaceVariant,
                    onPressed: () => _showNotification('لديك 3 تنبيهات جديدة'),
                  ),
                  Positioned(
                    top: 6,
                    left: 6,
                    child: Container(
                      padding: const EdgeInsets.all(3),
                      decoration: const BoxDecoration(
                        color: SmartAnalystTheme.error,
                        shape: BoxShape.circle,
                      ),
                      child: const Text(
                        '3',
                        style: TextStyle(
                          fontSize: 9,
                          fontWeight: FontWeight.bold,
                          color: Colors.white,
                        ),
                      ),
                    ),
                  ),
                ],
              ),
              const SizedBox(width: 8),

              Container(
                height: 24,
                width: 1,
                color: SmartAnalystTheme.surfaceContainerHigh,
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
                        'د. طارق السعدي',
                        style: TextStyle(
                          fontSize: 12.5,
                          fontWeight: FontWeight.bold,
                          color: SmartAnalystTheme.onSurface,
                        ),
                      ),
                      Text(
                        'خبير استراتيجيات',
                        style: TextStyle(
                          fontSize: 10.5,
                          color: SmartAnalystTheme.primary,
                          fontWeight: FontWeight.w500,
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(width: 8),
                  Container(
                    width: 34,
                    height: 34,
                    decoration: const BoxDecoration(
                      color: SmartAnalystTheme.primary,
                      shape: BoxShape.circle,
                    ),
                    child: const Icon(
                      Icons.person,
                      size: 18,
                      color: Colors.white,
                    ),
                  ),
                ],
              ),
            ],
          ),
        ],
      );
    },
  ),
);
  }

  // =========================================================================
  // Desktop Sidebar
  // =========================================================================
  Widget _buildSidebar() {
    return Container(
      width: 270,
      decoration: const BoxDecoration(
        color: SmartAnalystTheme.surfaceContainerLowest,
        border: Border(
          left: BorderSide(
              color: SmartAnalystTheme.surfaceContainer, width: 1),
        ),
      ),
      child: Column(
        children: [
          // Logo Header
          Container(
            height: 64,
            padding: const EdgeInsets.symmetric(horizontal: 12),
            decoration: BoxDecoration(
              color: SmartAnalystTheme.surfaceContainerLow
                  .withValues(alpha: 0.6),
            ),
            child: Row(
              children: [
                const StockMindLogoIcon(size: 28, borderRadius: 8),
                const SizedBox(width: 8),
                Expanded(
                  child: FittedBox(
                    fit: BoxFit.scaleDown,
                    alignment: Alignment.centerRight,
                    child: Column(
                      mainAxisAlignment: MainAxisAlignment.center,
                      crossAxisAlignment: CrossAxisAlignment.start,
                      mainAxisSize: MainAxisSize.min,
                      children: const [
                        Text(
                          'StockMind AI',
                          style: TextStyle(
                            fontSize: 14,
                            fontWeight: FontWeight.bold,
                            color: SmartAnalystTheme.primary,
                            height: 1.1,
                          ),
                        ),
                        SizedBox(height: 2),
                        Text(
                          'المحلل المالي الذكي',
                          style: TextStyle(
                            fontSize: 9.5,
                            color: SmartAnalystTheme.onSurfaceVariant,
                            fontWeight: FontWeight.w500,
                            height: 1.1,
                          ),
                        ),
                      ],
                    ),
                  ),
                ),
                Container(
                  padding:
                      const EdgeInsets.symmetric(horizontal: 7, vertical: 3),
                  decoration: BoxDecoration(
                    color: SmartAnalystTheme.secondaryContainer
                        .withValues(alpha: 0.3),
                    borderRadius: BorderRadius.circular(12),
                  ),
                  child: Row(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      Container(
                        width: 5,
                        height: 5,
                        decoration: const BoxDecoration(
                          color: SmartAnalystTheme.secondary,
                          shape: BoxShape.circle,
                        ),
                      ),
                      const SizedBox(width: 4),
                      const Text(
                        'متصل',
                        style: TextStyle(
                          fontSize: 10,
                          fontWeight: FontWeight.bold,
                          color: SmartAnalystTheme.secondary,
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
              padding: const EdgeInsets.all(12),
              children: [
                Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: const [
                    Text(
                      'قوائم التحليل',
                      style: TextStyle(
                        fontSize: 10.5,
                        fontWeight: FontWeight.bold,
                        color: SmartAnalystTheme.outline,
                        letterSpacing: 0.5,
                      ),
                    ),
                    Text(
                      'v2.4',
                      style: TextStyle(
                        fontSize: 10,
                        color: SmartAnalystTheme.outline,
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 8),
                _buildNavItem(
                  id: 'overview-dashboard',
                  title: 'لوحة التحليل',
                  icon: Icons.dashboard_outlined,
                ),
                _buildNavItem(
                  id: 'sales-analysis',
                  title: 'تحليل المبيعات',
                  icon: Icons.trending_up_rounded,
                ),
                _buildNavItem(
                  id: 'products-and-categories',
                  title: 'المنتجات والفئات',
                  icon: Icons.category_outlined,
                ),
                _buildNavItem(
                  id: 'inventory-analysis',
                  title: 'تحليل المخزون',
                  icon: Icons.inventory_2_outlined,
                ),
                _buildNavItem(
                  id: 'alerts-and-recommendations',
                  title: 'التنبيهات والتوصيات',
                  icon: Icons.notification_important_outlined,
                  badge: '5',
                  badgeColor: SmartAnalystTheme.errorContainer,
                  badgeTextColor: SmartAnalystTheme.onErrorContainer,
                ),
                _buildNavItem(
                  id: 'ai-market-analyst',
                  title: 'المحلل الذكي',
                  icon: Icons.psychology_rounded,
                  badge: 'AI PRO',
                  isActive: true,
                ),
                _buildNavItem(
                  id: 'data-quality',
                  title: 'جودة البيانات',
                  icon: Icons.verified_outlined,
                ),
                _buildNavItem(
                  id: 'analytics-log',
                  title: 'سجل التحليلات',
                  icon: Icons.receipt_long_outlined,
                ),
                _buildNavItem(
                  id: 'platform-settings',
                  title: 'الإعدادات',
                  icon: Icons.settings_outlined,
                ),
              ],
            ),
          ),

          // Model Efficiency Card at bottom
          Container(
            margin: const EdgeInsets.all(14),
            padding: const EdgeInsets.all(12),
            decoration: BoxDecoration(
              color: SmartAnalystTheme.surfaceContainerLow,
              borderRadius: BorderRadius.circular(12),
            ),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: const [
                    Text(
                      'كفاءة النموذج',
                      style: TextStyle(
                        fontSize: 11.5,
                        fontWeight: FontWeight.bold,
                        color: SmartAnalystTheme.onSurface,
                      ),
                    ),
                    Text(
                      '99.4%',
                      style: TextStyle(
                        fontSize: 11.5,
                        fontWeight: FontWeight.bold,
                        color: SmartAnalystTheme.primary,
                        fontFamily: 'monospace',
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 6),
                ClipRRect(
                  borderRadius: BorderRadius.circular(6),
                  child: Container(
                    height: 6,
                    color: SmartAnalystTheme.surfaceContainerHigh,
                    child: Align(
                      alignment: Alignment.centerRight,
                      child: FractionallySizedBox(
                        widthFactor: 0.994,
                        child: Container(
                          color: SmartAnalystTheme.primary,
                        ),
                      ),
                    ),
                  ),
                ),
                const SizedBox(height: 8),
                Row(
                  children: const [
                    Icon(
                      Icons.bolt_rounded,
                      size: 15,
                      color: SmartAnalystTheme.secondary,
                    ),
                    SizedBox(width: 4),
                    Text(
                      'تحديث تلقائي مستمر',
                      style: TextStyle(
                        fontSize: 10.5,
                        color: SmartAnalystTheme.onSurfaceVariant,
                      ),
                    ),
                  ],
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildNavItem({
    required String id,
    required String title,
    required IconData icon,
    String? badge,
    Color? badgeColor,
    Color? badgeTextColor,
    bool isActive = false,
  }) {
    final active = isActive || _activeNavId == id;
    return Padding(
      padding: const EdgeInsets.only(bottom: 4),
      child: Material(
        color: Colors.transparent,
        child: InkWell(
          onTap: () {
            setState(() => _activeNavId = id);
            widget.onNavSelected?.call(id);
            if (id == 'overview-dashboard' && widget.onBackToDashboard != null) {
              widget.onBackToDashboard!();
            } else if (id == 'alerts-and-recommendations') {
              Navigator.of(context).push(
                MaterialPageRoute(
                  builder: (ctx) => AlertsRecommendationsScreen(
                    fileName: widget.fileName,
                    onBackToDashboard: () => Navigator.of(ctx).pop(),
                  ),
                ),
              );
            }
          },
          borderRadius: BorderRadius.circular(10),
          child: Container(
            padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 9),
            decoration: BoxDecoration(
              color: active
                  ? SmartAnalystTheme.primaryContainer
                  : Colors.transparent,
              borderRadius: BorderRadius.circular(10),
              boxShadow: active ? SmartAnalystTheme.buttonShadow : null,
            ),
            child: Row(
              children: [
                Icon(
                  icon,
                  size: 19,
                  color: active
                      ? SmartAnalystTheme.onPrimaryContainer
                      : SmartAnalystTheme.onSurfaceVariant,
                ),
                const SizedBox(width: 10),
                Expanded(
                  child: Text(
                    title,
                    style: TextStyle(
                      fontSize: 12.5,
                      fontWeight: active ? FontWeight.bold : FontWeight.w500,
                      color: active
                          ? Colors.white
                          : SmartAnalystTheme.onSurfaceVariant,
                    ),
                  ),
                ),
                if (badge != null)
                  Container(
                    padding:
                        const EdgeInsets.symmetric(horizontal: 7, vertical: 2),
                    decoration: BoxDecoration(
                      color: badgeColor ??
                          (active
                              ? Colors.white.withValues(alpha: 0.15)
                              : SmartAnalystTheme.primary.withValues(alpha: 0.1)),
                      borderRadius: BorderRadius.circular(10),
                    ),
                    child: Text(
                      badge,
                      style: TextStyle(
                        fontSize: 10,
                        fontWeight: FontWeight.bold,
                        color: badgeTextColor ??
                            (active ? Colors.white : SmartAnalystTheme.primary),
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

}
