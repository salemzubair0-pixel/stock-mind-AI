import 'dart:math' as math;
import 'package:flutter/material.dart';
import 'stockmind_logo_icon.dart';

class FileProcessingView extends StatefulWidget {
  final String fileName;
  final String fileSizeFormatted;
  final int totalRows;
  final int totalColumns;
  final double progress; // visual progress based on completed server stages
  final int activeStepIndex; // 0 to 3
  final bool isWaitingForServer;
  final int elapsedSeconds;
  final VoidCallback onCancel;

  const FileProcessingView({
    super.key,
    required this.fileName,
    required this.fileSizeFormatted,
    this.totalRows = 0,
    this.totalColumns = 0,
    required this.progress,
    required this.activeStepIndex,
    this.isWaitingForServer = false,
    this.elapsedSeconds = 0,
    required this.onCancel,
  });

  @override
  State<FileProcessingView> createState() => _FileProcessingViewState();
}

class _FileProcessingViewState extends State<FileProcessingView>
    with TickerProviderStateMixin {
  late AnimationController _rippleController;
  late AnimationController _pulseController;
  late Animation<double> _pulseAnimation;
  late AnimationController _arcController;

  static const List<String> _processingSteps = [
    'قراءة وفك تشفير بنية الملف وتجهيز المصفوفة الرقمية',
    'فحص وتدقيق السجلات المحاسبية واستخلاص الاتجاهات',
    'الاتصال بالخادم (Django AI Engine) وتوليد التنبؤات الذكية',
    'بناء وتجهيز لوحة المؤشرات التفاعلية (Dashboard)',
  ];

  @override
  void initState() {
    super.initState();

    _rippleController = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 2200),
    )..repeat();

    _pulseController = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 1400),
    )..repeat(reverse: true);

    _pulseAnimation = Tween<double>(begin: 0.95, end: 1.05).animate(
      CurvedAnimation(parent: _pulseController, curve: Curves.easeInOut),
    );

    _arcController = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 2800),
    )..repeat();
  }

  @override
  void dispose() {
    _rippleController.dispose();
    _pulseController.dispose();
    _arcController.dispose();
    super.dispose();
  }

  String _formatNumber(int number) {
    return number.toString().replaceAllMapped(
          RegExp(r'(\d{1,3})(?=(\d{3})+(?!\d))'),
          (Match m) => '${m[1]},',
        );
  }

  @override
  Widget build(BuildContext context) {
    final pct = (widget.progress * 100).clamp(0, 100).toInt();
    final isMobile = MediaQuery.sizeOf(context).width < 768;

    if (isMobile) {
      return _buildLuxuryProcessingView(context, pct, isDesktop: false);
    }
    return _buildDesktopView(context, pct);
  }

  // =====================================================================
  // Ultra-Luxurious Processing Screen for Web & Mobile
  // =====================================================================
  Widget _buildLuxuryProcessingView(BuildContext context, int pct, {required bool isDesktop}) {
    final screenHeight = MediaQuery.sizeOf(context).height;
    final isCompact = screenHeight < 720;

    return Container(
      width: double.infinity,
      constraints: BoxConstraints(
        minHeight: screenHeight > 100 ? screenHeight - 90 : 600,
      ),
      decoration: const BoxDecoration(
        gradient: LinearGradient(
          begin: Alignment.topCenter,
          end: Alignment.bottomCenter,
          colors: [
            Color(0xFFFFFFFF), // Crisp pure white
            Color(0xFFF0FDF4), // Luxurious soft pearl mint
            Color(0xFFF8FAFC), // Ultra-clean slate
          ],
          stops: [0.0, 0.45, 1.0],
        ),
      ),
      child: Stack(
        alignment: Alignment.center,
        children: [
          // 1. Ambient Emerald/Teal Radial Glow behind Logo
          Positioned(
            top: isCompact ? 30 : 60,
            child: Container(
              width: 320,
              height: 320,
              decoration: BoxDecoration(
                shape: BoxShape.circle,
                gradient: RadialGradient(
                  colors: [
                    const Color(0xFF10B981).withValues(alpha: 0.14),
                    const Color(0xFF0F766E).withValues(alpha: 0.05),
                    Colors.transparent,
                  ],
                ),
              ),
            ),
          ),

          // 2. Main Content Center Column
          Center(
            child: Container(
              constraints: BoxConstraints(maxWidth: isDesktop ? 620 : double.infinity),
              child: Padding(
                padding: EdgeInsets.symmetric(horizontal: isDesktop ? 36 : 24, vertical: 24),
                child: Column(
                  mainAxisAlignment: MainAxisAlignment.center,
                  crossAxisAlignment: CrossAxisAlignment.center,
                  children: [
                SizedBox(height: isCompact ? 16 : 32),

                // Disney+ Inspired Cosmic Glowing Arc + StockMind Logo
                SizedBox(
                  width: 240,
                  height: 170,
                  child: Stack(
                    alignment: Alignment.center,
                    children: [
                      // Glowing Curved Arc with Moving Starlight
                      AnimatedBuilder(
                        animation: _arcController,
                        builder: (context, child) {
                          return CustomPaint(
                            size: const Size(230, 160),
                            painter: _DisneyStyleGlowingArcPainter(
                              progress: _arcController.value,
                            ),
                          );
                        },
                      ),

                      // User's Converted StockMind SVG Logo with Pulsing Animation
                      AnimatedBuilder(
                        animation: _pulseAnimation,
                        builder: (context, child) {
                          return Transform.scale(
                            scale: _pulseAnimation.value,
                            child: StockMindLogoIcon(
                              size: 88,
                              borderRadius: 22,
                              shadows: [
                                BoxShadow(
                                  color: const Color(0xFF0F766E).withValues(alpha: 0.25),
                                  blurRadius: 28,
                                  offset: const Offset(0, 10),
                                ),
                                BoxShadow(
                                  color: const Color(0xFF10B981).withValues(alpha: 0.2),
                                  blurRadius: 14,
                                  offset: const Offset(0, 4),
                                ),
                              ],
                            ),
                          );
                        },
                      ),
                    ],
                  ),
                ),

                const SizedBox(height: 6),

                // Brand Title in Obsidian Slate
                const Text(
                  'StockMind AI',
                  style: TextStyle(
                    fontSize: 20,
                    fontWeight: FontWeight.w900,
                    letterSpacing: 2.4,
                    color: Color(0xFF0F172A),
                  ),
                ),

                SizedBox(height: isCompact ? 22 : 32),

                // "جاري المعالجة..." (As requested by the user)
                const Text(
                  'جاري المعالجة...',
                  textAlign: TextAlign.center,
                  style: TextStyle(
                    fontSize: 24,
                    fontWeight: FontWeight.w800,
                    color: Color(0xFF0F172A),
                    letterSpacing: -0.4,
                    shadows: [
                      Shadow(
                        color: Color(0x3310B981),
                        blurRadius: 16,
                      ),
                    ],
                  ),
                ),

                const SizedBox(height: 10),

                // Active Stage Description with Smooth Animated Fade
                SizedBox(
                  height: 40,
                  child: Center(
                    child: AnimatedSwitcher(
                      duration: const Duration(milliseconds: 350),
                      child: Text(
                        _processingSteps[widget.activeStepIndex.clamp(0, _processingSteps.length - 1)],
                        key: ValueKey(widget.activeStepIndex),
                        textAlign: TextAlign.center,
                        maxLines: 2,
                        overflow: TextOverflow.ellipsis,
                        style: const TextStyle(
                          fontSize: 12.5,
                          fontWeight: FontWeight.w500,
                          color: Color(0xFF64748B),
                          height: 1.5,
                        ),
                      ),
                    ),
                  ),
                ),

                SizedBox(height: isCompact ? 18 : 26),

                // Ultra-Luxurious Sleek Loading Bar
                Container(
                  constraints: const BoxConstraints(maxWidth: 290),
                  child: Column(
                    children: [
                      // The Track & Glowing Fill
                      Container(
                        height: 7,
                        decoration: BoxDecoration(
                          color: const Color(0xFFE2E8F0),
                          borderRadius: BorderRadius.circular(10),
                          border: Border.all(
                            color: const Color(0xFFCBD5E1),
                            width: 0.8,
                          ),
                        ),
                        child: Stack(
                          children: [
                            AnimatedFractionallySizedBox(
                              duration: const Duration(milliseconds: 140),
                              curve: Curves.easeOutCubic,
                              widthFactor: widget.progress.clamp(0.04, 1.0),
                              child: Container(
                                decoration: BoxDecoration(
                                  gradient: const LinearGradient(
                                    colors: [
                                      Color(0xFF0F766E),
                                      Color(0xFF10B981),
                                      Color(0xFF34D399),
                                    ],
                                  ),
                                  borderRadius: BorderRadius.circular(10),
                                  boxShadow: [
                                    BoxShadow(
                                      color: const Color(0xFF10B981).withValues(alpha: 0.45),
                                      blurRadius: 10,
                                      spreadRadius: 1,
                                    ),
                                  ],
                                ),
                              ),
                            ),
                          ],
                        ),
                      ),

                      const SizedBox(height: 10),

                      // Percentage & Stage Row
                      Row(
                        mainAxisAlignment: MainAxisAlignment.spaceBetween,
                        children: [
                          Text(
                            '$pct% مكتمل',
                            style: TextStyle(
                              fontSize: 13,
                              fontWeight: FontWeight.w800,
                              color: pct >= 100
                                  ? const Color(0xFF047857)
                                  : const Color(0xFF065F46),
                            ),
                          ),
                          Text(
                            pct >= 100
                                ? 'اكتملت المعالجة بنجاح'
                                : widget.isWaitingForServer
                                    ? 'بانتظار الخادم • ${widget.elapsedSeconds} ثانية'
                                    : 'المرحلة ${(widget.activeStepIndex + 1).clamp(1, 4)} من 4',
                            style: TextStyle(
                              fontSize: 11.5,
                              fontWeight: FontWeight.w600,
                              color: pct >= 100
                                  ? const Color(0xFF047857)
                                  : const Color(0xFF64748B),
                            ),
                          ),
                        ],
                      ),
                    ],
                  ),
                ),

                SizedBox(height: isCompact ? 22 : 30),

                // Minimalist Glassmorphism File Details Chip
                Container(
                  padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 9),
                  decoration: BoxDecoration(
                    color: Colors.white,
                    borderRadius: BorderRadius.circular(24),
                    border: Border.all(color: const Color(0xFFE2E8F0)),
                    boxShadow: [
                      BoxShadow(
                        color: Colors.black.withValues(alpha: 0.04),
                        blurRadius: 14,
                        offset: const Offset(0, 4),
                      ),
                    ],
                  ),
                  child: Row(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      const Icon(Icons.table_chart_outlined, size: 15, color: Color(0xFF0F766E)),
                      const SizedBox(width: 8),
                      Flexible(
                        child: Text(
                          '${widget.fileName}  •  ${widget.totalRows > 0 ? '${_formatNumber(widget.totalRows)} سجلاً' : 'عدد السجلات غير متاح'}  •  ${widget.fileSizeFormatted}${widget.isWaitingForServer ? '  •  مضى ${widget.elapsedSeconds} ثانية' : ''}',
                          maxLines: 1,
                          overflow: TextOverflow.ellipsis,
                          style: const TextStyle(
                            fontSize: 11.5,
                            fontWeight: FontWeight.w600,
                            color: Color(0xFF334155),
                          ),
                        ),
                      ),
                    ],
                  ),
                ),

                SizedBox(height: isCompact ? 24 : 36),

                // Cancel Button with Subtle Glass Styling
                TextButton.icon(
                  onPressed: widget.onCancel,
                  style: TextButton.styleFrom(
                    foregroundColor: const Color(0xFF64748B),
                    padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 10),
                  ),
                  icon: const Icon(Icons.close_rounded, size: 15),
                  label: const Text(
                    'إلغاء المعالجة',
                    style: TextStyle(
                      fontSize: 12.5,
                      fontWeight: FontWeight.w600,
                    ),
                  ),
                ),

                const SizedBox(height: 12),

                // Security Indicator
                Row(
                  mainAxisSize: MainAxisSize.min,
                  children: const [
                    Icon(Icons.lock_outline_rounded, size: 12, color: Color(0xFF0F766E)),
                    SizedBox(width: 6),
                    Flexible(
                      child: Text(
                        'اتصال مشفر وآمن بالذكاء الاصطناعي',
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                        style: TextStyle(
                          fontSize: 10.5,
                          fontWeight: FontWeight.w500,
                          color: Color(0xFF64748B),
                        ),
                      ),
                    ),
                  ],
                ),

                SizedBox(height: isCompact ? 16 : 24),
              ],
            ),
          ),
        ),
      ),
    ],
  ),
);
}

  // =====================================================================
  // Web Desktop Processing Screen (Preserved 100% Intact)
  // =====================================================================
  Widget _buildDesktopView(BuildContext context, int pct) {
    return _buildLuxuryProcessingView(context, pct, isDesktop: true);
  }

  // ignore: unused_element
  Widget _buildLegacyDesktopView(BuildContext context, int pct) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.center,
      children: [
        const SizedBox(height: 12),

        // 1. Top Status Badge (Desktop)
        Container(
          padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 6),
          decoration: BoxDecoration(
            color: const Color(0xFFF0FDF4),
            borderRadius: BorderRadius.circular(20),
            border: Border.all(color: const Color(0xFFDCFCE7)),
          ),
          child: Row(
            mainAxisSize: MainAxisSize.min,
            children: [
              const SizedBox(
                width: 12,
                height: 12,
                child: CircularProgressIndicator(
                  strokeWidth: 2,
                  valueColor: AlwaysStoppedAnimation<Color>(Color(0xFF0F766E)),
                ),
              ),
              const SizedBox(width: 8),
              const Flexible(
                child: Text(
                  'جاري الاتصال بالخادم ومعالجة البيانات بالذكاء الاصطناعي',
                  textAlign: TextAlign.center,
                  style: TextStyle(
                    fontSize: 12,
                    fontWeight: FontWeight.w700,
                    color: Color(0xFF065F46),
                  ),
                ),
              ),
            ],
          ),
        ),

        const SizedBox(height: 14),

        // 2. Headline & Subtitle (Desktop)
        const Text(
          'جاري المعالجة واستخراج الرؤى الذكية',
          textAlign: TextAlign.center,
          style: TextStyle(
            fontSize: 28,
            fontWeight: FontWeight.w800,
            color: Color(0xFF0F172A),
            letterSpacing: -0.5,
          ),
        ),
        const SizedBox(height: 8),
        const Text(
          'يقوم StockMind AI بالتواصل مع الخادم لمعالجة المصفوفات، وفور استجابة السيرفر سيتم عرض شاشة الداش بورد.',
          textAlign: TextAlign.center,
          style: TextStyle(
            fontSize: 14,
            color: Color(0xFF475569),
            height: 1.5,
          ),
        ),

        const SizedBox(height: 28),

        // 3. Main Processing Card
        Center(
          child: Container(
            constraints: const BoxConstraints(maxWidth: 720),
            padding: const EdgeInsets.all(36),
            decoration: BoxDecoration(
              color: Colors.white,
              borderRadius: BorderRadius.circular(24),
              border: Border.all(color: const Color(0xFFE2E8F0), width: 1.2),
              boxShadow: [
                BoxShadow(
                  color: Colors.black.withValues(alpha: 0.04),
                  blurRadius: 24,
                  offset: const Offset(0, 8),
                ),
              ],
            ),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.center,
              children: [
                // Animated StockMind SVG Logo with Radar Waves
                AnimatedBuilder(
                  animation: Listenable.merge([_rippleController, _pulseAnimation]),
                  builder: (context, child) {
                    final ripple = _rippleController.value;
                    const radarSize = 140.0;
                    const logoSize = 80.0;

                    return SizedBox(
                      width: radarSize,
                      height: radarSize,
                      child: Stack(
                        alignment: Alignment.center,
                        children: [
                          // Outer Ripple 1
                          Container(
                            width: (radarSize * 0.6) + (ripple * (radarSize * 0.38)),
                            height: (radarSize * 0.6) + (ripple * (radarSize * 0.38)),
                            decoration: BoxDecoration(
                              borderRadius: BorderRadius.circular(24 + (ripple * 12)),
                              border: Border.all(
                                color: const Color(0xFF10B981).withValues(alpha: (1.0 - ripple) * 0.4),
                                width: 2,
                              ),
                            ),
                          ),
                          // Outer Ripple 2
                          Container(
                            width: (radarSize * 0.6) + (((ripple + 0.5) % 1.0) * (radarSize * 0.26)),
                            height: (radarSize * 0.6) + (((ripple + 0.5) % 1.0) * (radarSize * 0.26)),
                            decoration: BoxDecoration(
                              borderRadius: BorderRadius.circular(24),
                              border: Border.all(
                                color: const Color(0xFF0F766E).withValues(alpha: (1.0 - ((ripple + 0.5) % 1.0)) * 0.3),
                                width: 1.5,
                              ),
                            ),
                          ),
                          // StockMind Logo Icon with Pulsing Scale & Glow
                          Transform.scale(
                            scale: _pulseAnimation.value,
                            child: StockMindLogoIcon(
                              size: logoSize,
                              borderRadius: 20,
                              shadows: [
                                BoxShadow(
                                  color: const Color(0xFF0F766E).withValues(alpha: 0.35),
                                  blurRadius: 20,
                                  offset: const Offset(0, 8),
                                ),
                              ],
                            ),
                          ),
                        ],
                      ),
                    );
                  },
                ),

                const SizedBox(height: 20),

                // Processing Indicator Text
                Text(
                  'جاري معالجة البيانات ($pct%)',
                  textAlign: TextAlign.center,
                  style: const TextStyle(
                    fontSize: 22,
                    fontWeight: FontWeight.w800,
                    color: Color(0xFF0F172A),
                  ),
                ),
                const SizedBox(height: 8),
                const Text(
                  'يرجى الانتظار لحظات، جاري رفع وتحليل السجلات واستقبال استجابة السيرفر...',
                  textAlign: TextAlign.center,
                  style: TextStyle(
                    fontSize: 13,
                    color: Color(0xFF64748B),
                    height: 1.5,
                  ),
                ),

                const SizedBox(height: 24),

                // File Details Box
                Container(
                  padding: const EdgeInsets.symmetric(horizontal: 18, vertical: 14),
                  decoration: BoxDecoration(
                    color: const Color(0xFFF8FAFC),
                    borderRadius: BorderRadius.circular(16),
                    border: Border.all(color: const Color(0xFFE2E8F0)),
                  ),
                  child: Row(
                    children: [
                      Container(
                        width: 38,
                        height: 38,
                        decoration: BoxDecoration(
                          color: Colors.white,
                          borderRadius: BorderRadius.circular(10),
                          border: Border.all(color: const Color(0xFFCBD5E1)),
                        ),
                        child: const Center(
                          child: Icon(Icons.table_chart_outlined, color: Color(0xFF0F766E), size: 19),
                        ),
                      ),
                      const SizedBox(width: 10),
                      Expanded(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          mainAxisSize: MainAxisSize.min,
                          children: [
                            Text(
                              widget.fileName,
                              style: const TextStyle(
                                fontSize: 13.5,
                                fontWeight: FontWeight.w800,
                                color: Color(0xFF0F172A),
                              ),
                              maxLines: 1,
                              overflow: TextOverflow.ellipsis,
                            ),
                            const SizedBox(height: 2),
                            Text(
                              '${widget.totalRows > 0 ? '${_formatNumber(widget.totalRows)} سجلاً' : 'عدد السجلات غير متاح'} • ${widget.totalColumns > 0 ? '${widget.totalColumns} أعمدة' : 'عدد الأعمدة غير متاح'} • ${widget.fileSizeFormatted}${widget.isWaitingForServer ? ' • مضى ${widget.elapsedSeconds} ثانية' : ''}',
                              style: const TextStyle(
                                fontSize: 11,
                                color: Color(0xFF64748B),
                              ),
                              maxLines: 1,
                              overflow: TextOverflow.ellipsis,
                            ),
                          ],
                        ),
                      ),
                      const SizedBox(width: 8),
                      Container(
                        padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
                        decoration: BoxDecoration(
                          color: const Color(0xFFDCFCE7),
                          borderRadius: BorderRadius.circular(20),
                          border: Border.all(color: const Color(0xFFBBF7D0)),
                        ),
                        child: Text(
                          '$pct% مكتمل',
                          style: const TextStyle(
                            fontSize: 11.5,
                            fontWeight: FontWeight.w700,
                            color: Color(0xFF065F46),
                          ),
                        ),
                      ),
                    ],
                  ),
                ),

                const SizedBox(height: 20),

                // Smooth Progress Bar
                ClipRRect(
                  borderRadius: BorderRadius.circular(8),
                  child: LinearProgressIndicator(
                    value: widget.progress.clamp(0.02, 1.0),
                    minHeight: 8,
                    backgroundColor: const Color(0xFFE2E8F0),
                    valueColor: const AlwaysStoppedAnimation<Color>(Color(0xFF0F766E)),
                  ),
                ),

                const SizedBox(height: 24),

                // Checklist / Steps
                Container(
                  padding: const EdgeInsets.all(16),
                  decoration: BoxDecoration(
                    color: Colors.white,
                    borderRadius: BorderRadius.circular(16),
                    border: Border.all(color: const Color(0xFFE2E8F0)),
                  ),
                  child: Column(
                    children: [
                      for (int i = 0; i < _processingSteps.length; i++) ...[
                        _buildStepItem(
                          stepIndex: i,
                          title: _processingSteps[i],
                          isActive: widget.activeStepIndex == i,
                          isDone: widget.activeStepIndex > i,
                        ),
                        if (i < _processingSteps.length - 1)
                          const Divider(height: 16, thickness: 0.8, color: Color(0xFFF1F5F9)),
                      ],
                    ],
                  ),
                ),

                const SizedBox(height: 24),

                // Cancel button
                OutlinedButton.icon(
                  onPressed: widget.onCancel,
                  style: OutlinedButton.styleFrom(
                    foregroundColor: const Color(0xFF64748B),
                    side: const BorderSide(color: Color(0xFFCBD5E1)),
                    padding: const EdgeInsets.symmetric(horizontal: 24, vertical: 12),
                    shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(10)),
                  ),
                  icon: const Icon(Icons.close_rounded, size: 16),
                  label: const Text(
                    'إلغاء المعالجة',
                    style: TextStyle(fontSize: 13, fontWeight: FontWeight.w600),
                  ),
                ),

                const SizedBox(height: 16),

                // Security pill
                Container(
                  padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 6),
                  decoration: BoxDecoration(
                    color: const Color(0xFFF8FAFC),
                    borderRadius: BorderRadius.circular(20),
                    border: Border.all(color: const Color(0xFFE2E8F0)),
                  ),
                  child: Row(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      const Icon(Icons.lock_outline_rounded, size: 13, color: Color(0xFF0F766E)),
                      const SizedBox(width: 6),
                      Flexible(
                        child: Text(
                          'اتصال آمن ومشفر مع السيرفر • التوافق الكامل مع معايير الأمان المالي',
                          textAlign: TextAlign.center,
                          style: const TextStyle(
                            fontSize: 11,
                            fontWeight: FontWeight.w600,
                            color: Color(0xFF64748B),
                          ),
                        ),
                      ),
                    ],
                  ),
                ),
              ],
            ),
          ),
        ),

        const SizedBox(height: 32),
      ],
    );
  }

  Widget _buildStepItem({
    required int stepIndex,
    required String title,
    required bool isActive,
    required bool isDone,
  }) {
    Color iconColor;
    Widget iconWidget;

    if (isDone) {
      iconColor = const Color(0xFF10B981);
      iconWidget = const Icon(Icons.check_circle_rounded, size: 18, color: Color(0xFF10B981));
    } else if (isActive) {
      iconColor = const Color(0xFF0F766E);
      iconWidget = const SizedBox(
        width: 14,
        height: 14,
        child: CircularProgressIndicator(
          strokeWidth: 2,
          valueColor: AlwaysStoppedAnimation<Color>(Color(0xFF0F766E)),
        ),
      );
    } else {
      iconColor = const Color(0xFF94A3B8);
      iconWidget = Container(
        width: 8,
        height: 8,
        decoration: BoxDecoration(
          color: iconColor.withValues(alpha: 0.5),
          shape: BoxShape.circle,
        ),
      );
    }

    return Row(
      children: [
        Container(
          width: 24,
          alignment: Alignment.center,
          child: iconWidget,
        ),
        const SizedBox(width: 10),
        Expanded(
          child: Text(
            title,
            textAlign: TextAlign.right,
            style: TextStyle(
              fontSize: 12.5,
              fontWeight: isActive || isDone ? FontWeight.w700 : FontWeight.w500,
              color: isDone
                  ? const Color(0xFF0F172A)
                  : (isActive ? const Color(0xFF0F766E) : const Color(0xFF94A3B8)),
            ),
          ),
        ),
      ],
    );
  }
}

/// Custom painter for the signature Disney+ style cosmic glowing energy arc.
class _DisneyStyleGlowingArcPainter extends CustomPainter {
  final double progress;

  _DisneyStyleGlowingArcPainter({required this.progress});

  @override
  void paint(Canvas canvas, Size size) {
    final rect = Rect.fromLTWH(0, 0, size.width, size.height);

    // Quadratic Bezier Arc curving majestically over the logo
    final path = Path();
    path.moveTo(size.width * 0.06, size.height * 0.82);
    path.quadraticBezierTo(
      size.width * 0.5,
      -size.height * 0.14,
      size.width * 0.94,
      size.height * 0.82,
    );

    // 1. Soft Emerald/Teal Glow Blur (Ambient Light on Light Background)
    final glowPaint = Paint()
      ..style = PaintingStyle.stroke
      ..strokeWidth = 7.0
      ..strokeCap = StrokeCap.round
      ..maskFilter = const MaskFilter.blur(BlurStyle.normal, 8)
      ..shader = LinearGradient(
        colors: [
          const Color(0xFF10B981).withValues(alpha: 0.0),
          const Color(0xFF0F766E).withValues(alpha: 0.25),
          const Color(0xFF0D9488).withValues(alpha: 0.5),
          const Color(0xFF10B981).withValues(alpha: 0.3),
          const Color(0xFF10B981).withValues(alpha: 0.0),
        ],
        stops: const [0.0, 0.25, 0.5, 0.75, 1.0],
      ).createShader(rect);

    canvas.drawPath(path, glowPaint);

    // 2. Sharp Radiant Core Line (Vibrant Teal & Emerald)
    final corePaint = Paint()
      ..style = PaintingStyle.stroke
      ..strokeWidth = 2.6
      ..strokeCap = StrokeCap.round
      ..shader = LinearGradient(
        colors: [
          const Color(0xFF10B981).withValues(alpha: 0.0),
          const Color(0xFF0F766E).withValues(alpha: 0.85),
          const Color(0xFF10B981),
          const Color(0xFF0D9488).withValues(alpha: 0.85),
          const Color(0xFF10B981).withValues(alpha: 0.0),
        ],
        stops: const [0.0, 0.25, 0.5, 0.75, 1.0],
      ).createShader(rect);

    canvas.drawPath(path, corePaint);

    // 3. Animated Star Sparkle Traversing the Arc
    final pathMetrics = path.computeMetrics().toList();
    if (pathMetrics.isNotEmpty) {
      final metric = pathMetrics.first;
      final offsetFactor = (1.0 + math.sin((progress * 2 * math.pi) - (math.pi / 2))) / 2.0;
      final tangent = metric.getTangentForOffset(metric.length * offsetFactor);
      if (tangent != null) {
        final sparkCenter = tangent.position;

        // Sparkle Glow
        final sparkGlow = Paint()
          ..color = const Color(0xFF10B981).withValues(alpha: 0.6)
          ..maskFilter = const MaskFilter.blur(BlurStyle.normal, 7);
        canvas.drawCircle(sparkCenter, 6, sparkGlow);

        // Core Light Dot
        final sparkCore = Paint()..color = const Color(0xFF065F46);
        canvas.drawCircle(sparkCenter, 2.5, sparkCore);
      }
    }
  }

  @override
  bool shouldRepaint(covariant _DisneyStyleGlowingArcPainter oldDelegate) {
    return oldDelegate.progress != progress;
  }
}
