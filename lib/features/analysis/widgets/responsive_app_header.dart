import 'package:flutter/material.dart';
import '../screens/unified_analysis_screen.dart';

class ResponsiveAppHeader extends StatefulWidget implements PreferredSizeWidget {
  final VoidCallback? onReset;
  final VoidCallback? onHelp;
  final VoidCallback? onProfile;
  final AnalysisScreenState currentState;
  final void Function(AnalysisScreenState state)? onStateSelect;

  const ResponsiveAppHeader({
    super.key,
    this.onReset,
    this.onHelp,
    this.onProfile,
    this.currentState = AnalysisScreenState.idle,
    this.onStateSelect,
  });

  @override
  Size get preferredSize => const Size.fromHeight(132);

  @override
  State<ResponsiveAppHeader> createState() => _ResponsiveAppHeaderState();
}

class _ResponsiveAppHeaderState extends State<ResponsiveAppHeader>
    with SingleTickerProviderStateMixin {
  late AnimationController _pulseController;
  late Animation<double> _pulseAnimation;

  @override
  void initState() {
    super.initState();
    _pulseController = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 1500),
    )..repeat(reverse: true);

    _pulseAnimation = Tween<double>(begin: 0.5, end: 1.0).animate(
      CurvedAnimation(parent: _pulseController, curve: Curves.easeInOut),
    );
  }

  @override
  void dispose() {
    _pulseController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Container(
      decoration: const BoxDecoration(
        color: Colors.white,
        border: Border(
          bottom: BorderSide(color: Color(0xFFF1F5F9), width: 1.5),
        ),
      ),
      child: SafeArea(
        bottom: false,
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            // Top Primary Navigation Bar
            Container(
              height: 68,
              padding: const EdgeInsets.symmetric(horizontal: 24),
              child: LayoutBuilder(
                builder: (context, constraints) {
                  final isDesktop = constraints.maxWidth >= 900;

                  return Row(
                    children: [
                      // Right in RTL: Brand
                      _buildBrandLogo(),

                      const Spacer(),

                      // Center: Multi-Step Navigation Tabs (Desktop only)
                      if (isDesktop) _buildNavigationTabs(),

                      if (isDesktop) const Spacer(),

                      // Left in RTL: Live Analyst Status, Language, Help, Profile
                      _buildUserActions(isCompact: !isDesktop),
                    ],
                  );
                },
              ),
            ),

            // Secondary Sub-Bar (State specific)
            _buildStateSubHeader(),
          ],
        ),
      ),
    );
  }

  Widget _buildBrandLogo() {
    return MouseRegion(
      cursor: SystemMouseCursors.click,
      child: GestureDetector(
        onTap: widget.onReset,
        child: Row(
          mainAxisSize: MainAxisSize.min,
          children: [
            Container(
              width: 38,
              height: 38,
              decoration: BoxDecoration(
                color: const Color(0xFF0F2F28),
                borderRadius: BorderRadius.circular(10),
                boxShadow: [
                  BoxShadow(
                    color: const Color(0xFF0F2F28).withValues(alpha: 0.15),
                    blurRadius: 8,
                    offset: const Offset(0, 2),
                  ),
                ],
              ),
              child: const Center(
                child: Icon(
                  Icons.trending_up_rounded,
                  color: Color(0xFF10B981),
                  size: 22,
                ),
              ),
            ),
            const SizedBox(width: 10),
            Column(
              mainAxisAlignment: MainAxisAlignment.center,
              crossAxisAlignment: CrossAxisAlignment.start,
              children: const [
                Text(
                  'StockMind AI',
                  style: TextStyle(
                    fontSize: 16,
                    fontWeight: FontWeight.w800,
                    color: Color(0xFF0F172A),
                    letterSpacing: -0.2,
                  ),
                ),
                Text(
                  'منصة ذكاء الأعمال والتحليلات المالية',
                  style: TextStyle(
                    fontSize: 9.5,
                    color: Color(0xFF64748B),
                    fontWeight: FontWeight.w500,
                  ),
                ),
              ],
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildNavigationTabs() {
    return Container(
      padding: const EdgeInsets.all(4),
      decoration: BoxDecoration(
        color: const Color(0xFFF1F5F9),
        borderRadius: BorderRadius.circular(30),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          // Step 1: Active
          Container(
            padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 7),
            decoration: BoxDecoration(
              color: const Color(0xFF064E3B),
              borderRadius: BorderRadius.circular(24),
              boxShadow: [
                BoxShadow(
                  color: const Color(0xFF064E3B).withValues(alpha: 0.2),
                  blurRadius: 6,
                  offset: const Offset(0, 2),
                ),
              ],
            ),
            child: const Text(
              'الخطوة 1: استيراد البيانات',
              style: TextStyle(
                color: Colors.white,
                fontSize: 12.5,
                fontWeight: FontWeight.w700,
              ),
            ),
          ),
          const SizedBox(width: 4),
          _buildNavTabItem('الخطوة 2: المعالجة والتحليل الذكي'),
          const SizedBox(width: 4),
          _buildNavTabItem('تقارير واستراتيجيات الاستثمار'),
        ],
      ),
    );
  }

  Widget _buildNavTabItem(String title) {
    return MouseRegion(
      cursor: SystemMouseCursors.click,
      child: Container(
        padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 7),
        decoration: BoxDecoration(
          borderRadius: BorderRadius.circular(24),
        ),
        child: Text(
          title,
          style: const TextStyle(
            color: Color(0xFF475569),
            fontSize: 12,
            fontWeight: FontWeight.w600,
          ),
        ),
      ),
    );
  }

  Widget _buildUserActions({required bool isCompact}) {
    return Row(
      mainAxisSize: MainAxisSize.min,
      children: [
        // Live AI Analyst Badge
        if (!isCompact)
          Container(
            padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
            decoration: BoxDecoration(
              color: const Color(0xFFF0FDF4),
              borderRadius: BorderRadius.circular(20),
              border: Border.all(color: const Color(0xFFDCFCE7), width: 1),
            ),
            child: Row(
              mainAxisSize: MainAxisSize.min,
              children: [
                AnimatedBuilder(
                  animation: _pulseAnimation,
                  builder: (context, child) {
                    return Container(
                      width: 8,
                      height: 8,
                      decoration: BoxDecoration(
                        color: const Color(0xFF10B981).withValues(alpha: _pulseAnimation.value),
                        shape: BoxShape.circle,
                        boxShadow: [
                          BoxShadow(
                            color: const Color(0xFF10B981).withValues(alpha: 0.4),
                            blurRadius: 4,
                            spreadRadius: 1,
                          ),
                        ],
                      ),
                    );
                  },
                ),
                const SizedBox(width: 8),
                const Text(
                  'محلل استثماري مباشر',
                  style: TextStyle(
                    fontSize: 11.5,
                    fontWeight: FontWeight.w700,
                    color: Color(0xFF065F46),
                  ),
                ),
              ],
            ),
          ),

        if (!isCompact) const SizedBox(width: 14),

        // Language Selector
        MouseRegion(
          cursor: SystemMouseCursors.click,
          child: Row(
            mainAxisSize: MainAxisSize.min,
            children: const [
              Icon(Icons.language_rounded, size: 18, color: Color(0xFF475569)),
              SizedBox(width: 5),
              Text(
                'العربية',
                style: TextStyle(
                  fontSize: 12,
                  fontWeight: FontWeight.w600,
                  color: Color(0xFF334155),
                ),
              ),
            ],
          ),
        ),

        const SizedBox(width: 12),

        // Help Icon
        MouseRegion(
          cursor: SystemMouseCursors.click,
          child: GestureDetector(
            onTap: widget.onHelp,
            child: Container(
              width: 32,
              height: 32,
              decoration: BoxDecoration(
                shape: BoxShape.circle,
                border: Border.all(color: const Color(0xFFCBD5E1), width: 1.2),
              ),
              child: const Center(
                child: Icon(
                  Icons.help_outline_rounded,
                  size: 17,
                  color: Color(0xFF475569),
                ),
              ),
            ),
          ),
        ),

        const SizedBox(width: 10),

        // User Profile
        MouseRegion(
          cursor: SystemMouseCursors.click,
          child: GestureDetector(
            onTap: widget.onProfile,
            child: Container(
              width: 34,
              height: 34,
              decoration: const BoxDecoration(
                color: Color(0xFF0F766E),
                shape: BoxShape.circle,
              ),
              child: const Center(
                child: Icon(
                  Icons.person_rounded,
                  size: 19,
                  color: Colors.white,
                ),
              ),
            ),
          ),
        ),
      ],
    );
  }

  Widget _buildStateSubHeader() {
    return Container(
      height: 52,
      padding: const EdgeInsets.symmetric(horizontal: 32),
      decoration: const BoxDecoration(
        color: Color(0xFFFAFCFD),
        border: Border(
          bottom: BorderSide(color: Color(0xFFF1F5F9), width: 1),
        ),
      ),
      child: LayoutBuilder(
        builder: (context, constraints) {
          switch (widget.currentState) {
            case AnalysisScreenState.uploadSuccess:
              return _buildSuccessSubBar();
            case AnalysisScreenState.uploadError:
              return _buildErrorSubBar();
            case AnalysisScreenState.uploading:
              return _buildUploadingSubBar();
            case AnalysisScreenState.staged:
              return _buildStagedSubBar();
            case AnalysisScreenState.idle:
            default:
              return _buildIdleSubBar();
          }
        },
      ),
    );
  }

  // SubBar for Image 1: Success State
  Widget _buildSuccessSubBar() {
    return Row(
      mainAxisAlignment: MainAxisAlignment.spaceBetween,
      children: [
        // Left in RTL: TLS & Server Ready
        Row(
          mainAxisSize: MainAxisSize.min,
          children: [
            Container(
              padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
              decoration: BoxDecoration(
                color: const Color(0xFFECFDF5),
                borderRadius: BorderRadius.circular(16),
                border: Border.all(color: const Color(0xFFA7F3D0)),
              ),
              child: Row(
                mainAxisSize: MainAxisSize.min,
                children: const [
                  Icon(Icons.circle, size: 7, color: Color(0xFF059669)),
                  SizedBox(width: 6),
                  Text(
                    'الخادم جاهز',
                    style: TextStyle(
                      fontSize: 11,
                      fontWeight: FontWeight.w700,
                      color: Color(0xFF059669),
                    ),
                  ),
                ],
              ),
            ),
            const SizedBox(width: 10),
            Row(
              mainAxisSize: MainAxisSize.min,
              children: const [
                Icon(Icons.shield_outlined, size: 15, color: Color(0xFF0F766E)),
                SizedBox(width: 5),
                Text(
                  'بروتوكول الفحص TLS 1.3 معزول',
                  style: TextStyle(
                    fontSize: 11.5,
                    fontWeight: FontWeight.w600,
                    color: Color(0xFF0F766E),
                  ),
                ),
              ],
            ),
          ],
        ),

        // Right in RTL: Stage 1 of 3
        Row(
          mainAxisSize: MainAxisSize.min,
          children: [
            Column(
              crossAxisAlignment: CrossAxisAlignment.end,
              mainAxisAlignment: MainAxisAlignment.center,
              children: const [
                Text(
                  'استيراد بيانات العمليات والسوق',
                  style: TextStyle(
                    fontSize: 13,
                    fontWeight: FontWeight.w800,
                    color: Color(0xFF0F172A),
                  ),
                ),
                Text(
                  'المرحلة 1 من 3 • جلسة استيراد مؤمنة',
                  style: TextStyle(
                    fontSize: 10,
                    color: Color(0xFF64748B),
                    fontWeight: FontWeight.w500,
                  ),
                ),
              ],
            ),
            const SizedBox(width: 10),
            Container(
              width: 26,
              height: 26,
              decoration: const BoxDecoration(
                color: Color(0xFF10B981),
                shape: BoxShape.circle,
              ),
              child: const Icon(
                Icons.check_rounded,
                color: Colors.white,
                size: 16,
              ),
            ),
          ],
        ),
      ],
    );
  }

  // SubBar for Image 2: Error State
  Widget _buildErrorSubBar() {
    return Row(
      mainAxisAlignment: MainAxisAlignment.spaceBetween,
      children: [
        // Left in RTL: Red Alert Pill
        Container(
          padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
          decoration: BoxDecoration(
            color: const Color(0xFFFEF2F2),
            borderRadius: BorderRadius.circular(16),
            border: Border.all(color: const Color(0xFFFECACA)),
          ),
          child: Row(
            mainAxisSize: MainAxisSize.min,
            children: const [
              Icon(Icons.error_outline_rounded, size: 14, color: Color(0xFFDC2626)),
              SizedBox(width: 6),
              Text(
                'حالة التحميل: انقطاع المعالجة',
                style: TextStyle(
                  fontSize: 11,
                  fontWeight: FontWeight.w700,
                  color: Color(0xFFDC2626),
                ),
              ),
            ],
          ),
        ),

        // Right in RTL: Horizontal Stepper
        Row(
          mainAxisSize: MainAxisSize.min,
          children: [
            const Text(
              'لوحة التقارير الاستثمارية',
              style: TextStyle(fontSize: 11.5, color: Color(0xFF94A3B8)),
            ),
            const SizedBox(width: 8),
            const Icon(Icons.arrow_back_rounded, size: 13, color: Color(0xFFCBD5E1)),
            const SizedBox(width: 8),
            const Text(
              'المعالجة والاستدلال الخوارزمي',
              style: TextStyle(fontSize: 11.5, color: Color(0xFF94A3B8)),
            ),
            const SizedBox(width: 8),
            const Icon(Icons.arrow_back_rounded, size: 13, color: Color(0xFFCBD5E1)),
            const SizedBox(width: 8),
            const Text(
              'استيراد البيانات المصدرية',
              style: TextStyle(
                fontSize: 12,
                fontWeight: FontWeight.w800,
                color: Color(0xFF0F172A),
              ),
            ),
            const SizedBox(width: 8),
            Container(
              width: 22,
              height: 22,
              decoration: BoxDecoration(
                color: const Color(0xFFFEE2E2),
                shape: BoxShape.circle,
                border: Border.all(color: const Color(0xFFFCA5A5)),
              ),
              child: const Center(
                child: Text(
                  '1',
                  style: TextStyle(
                    fontSize: 11,
                    fontWeight: FontWeight.bold,
                    color: Color(0xFFDC2626),
                  ),
                ),
              ),
            ),
          ],
        ),
      ],
    );
  }

  // SubBar for Image 3: Uploading State
  Widget _buildUploadingSubBar() {
    return Center(
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          // Step 3
          Row(
            mainAxisSize: MainAxisSize.min,
            children: [
              Container(
                width: 22,
                height: 22,
                decoration: const BoxDecoration(
                  color: Color(0xFFE2E8F0),
                  shape: BoxShape.circle,
                ),
                child: const Center(
                  child: Text(
                    '3',
                    style: TextStyle(
                      fontSize: 11,
                      fontWeight: FontWeight.bold,
                      color: Color(0xFF64748B),
                    ),
                  ),
                ),
              ),
              const SizedBox(width: 6),
              const Text(
                'المعالجة الذكية',
                style: TextStyle(fontSize: 11.5, color: Color(0xFF64748B)),
              ),
            ],
          ),

          const SizedBox(width: 14),
          Container(width: 50, height: 2, color: const Color(0xFFE2E8F0)),
          const SizedBox(width: 14),

          // Step 2: Active
          Row(
            mainAxisSize: MainAxisSize.min,
            children: [
              Container(
                width: 22,
                height: 22,
                decoration: const BoxDecoration(
                  color: Color(0xFF0F766E),
                  shape: BoxShape.circle,
                ),
                child: const Center(
                  child: Text(
                    '2',
                    style: TextStyle(
                      fontSize: 11,
                      fontWeight: FontWeight.bold,
                      color: Colors.white,
                    ),
                  ),
                ),
              ),
              const SizedBox(width: 6),
              const Text(
                'جاري الرفع المباشر',
                style: TextStyle(
                  fontSize: 12,
                  fontWeight: FontWeight.bold,
                  color: Color(0xFF0F172A),
                ),
              ),
            ],
          ),

          const SizedBox(width: 14),
          Container(width: 50, height: 2, color: const Color(0xFF10B981)),
          const SizedBox(width: 14),

          // Step 1: Done
          Row(
            mainAxisSize: MainAxisSize.min,
            children: [
              Container(
                width: 22,
                height: 22,
                decoration: const BoxDecoration(
                  color: Color(0xFF064E3B),
                  shape: BoxShape.circle,
                ),
                child: const Icon(
                  Icons.check_rounded,
                  color: Colors.white,
                  size: 14,
                ),
              ),
              const SizedBox(width: 6),
              const Text(
                'اختيار الملف',
                style: TextStyle(
                  fontSize: 11.5,
                  color: Color(0xFF064E3B),
                  fontWeight: FontWeight.w600,
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }

  // SubBar for Image 4: Staged State
  Widget _buildStagedSubBar() {
    return Center(
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          // Step 4
          _buildNumberedStep('4', 'التحليل النهائي', isActive: false),
          const SizedBox(width: 12),
          Container(width: 40, height: 2, color: const Color(0xFFE2E8F0)),
          const SizedBox(width: 12),

          // Step 3
          _buildNumberedStep('3', 'المعالجة الذكية', isActive: false),
          const SizedBox(width: 12),
          Container(width: 40, height: 2, color: const Color(0xFFE2E8F0)),
          const SizedBox(width: 12),

          // Step 2: Active
          Row(
            mainAxisSize: MainAxisSize.min,
            children: [
              Container(
                width: 24,
                height: 24,
                decoration: BoxDecoration(
                  color: const Color(0xFFE6F4EA),
                  shape: BoxShape.circle,
                  border: Border.all(color: const Color(0xFF0F766E), width: 1.5),
                ),
                child: const Center(
                  child: Icon(
                    Icons.cloud_upload_outlined,
                    size: 14,
                    color: Color(0xFF0F766E),
                  ),
                ),
              ),
              const SizedBox(width: 6),
              const Text(
                '2. رفع الحزمة',
                style: TextStyle(
                  fontSize: 12,
                  fontWeight: FontWeight.bold,
                  color: Color(0xFF0F172A),
                ),
              ),
            ],
          ),

          const SizedBox(width: 12),
          Container(width: 40, height: 2, color: const Color(0xFF064E3B)),
          const SizedBox(width: 12),

          // Step 1: Done
          Row(
            mainAxisSize: MainAxisSize.min,
            children: [
              Container(
                width: 24,
                height: 24,
                decoration: const BoxDecoration(
                  color: Color(0xFF064E3B),
                  shape: BoxShape.circle,
                ),
                child: const Icon(
                  Icons.check_rounded,
                  color: Colors.white,
                  size: 15,
                ),
              ),
              const SizedBox(width: 6),
              const Text(
                '1. تحديد الملف',
                style: TextStyle(
                  fontSize: 12,
                  fontWeight: FontWeight.bold,
                  color: Color(0xFF064E3B),
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }

  Widget _buildNumberedStep(String num, String label, {required bool isActive}) {
    return Row(
      mainAxisSize: MainAxisSize.min,
      children: [
        Container(
          width: 22,
          height: 22,
          decoration: BoxDecoration(
            color: isActive ? const Color(0xFF0F766E) : const Color(0xFFF1F5F9),
            shape: BoxShape.circle,
          ),
          child: Center(
            child: Text(
              num,
              style: TextStyle(
                fontSize: 11,
                fontWeight: FontWeight.bold,
                color: isActive ? Colors.white : const Color(0xFF94A3B8),
              ),
            ),
          ),
        ),
        const SizedBox(width: 6),
        Text(
          label,
          style: TextStyle(
            fontSize: 11.5,
            color: isActive ? const Color(0xFF0F172A) : const Color(0xFF94A3B8),
          ),
        ),
      ],
    );
  }

  // SubBar for Image 5: Idle Dropzone State
  Widget _buildIdleSubBar() {
    return Center(
      child: Container(
        padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 5),
        decoration: BoxDecoration(
          color: const Color(0xFFF0FDF4),
          borderRadius: BorderRadius.circular(20),
          border: Border.all(color: const Color(0xFFDCFCE7)),
        ),
        child: Row(
          mainAxisSize: MainAxisSize.min,
          children: const [
            Icon(Icons.circle, size: 7, color: Color(0xFF10B981)),
            SizedBox(width: 8),
            Text(
              'بوابة استيراد البيانات المالية والتشغيلية',
              style: TextStyle(
                fontSize: 12,
                fontWeight: FontWeight.w700,
                color: Color(0xFF065F46),
              ),
            ),
          ],
        ),
      ),
    );
  }
}
