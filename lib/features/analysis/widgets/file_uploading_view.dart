import 'package:flutter/material.dart';

class FileUploadingView extends StatefulWidget {
  final String fileName;
  final String fileSizeFormatted;
  final int fileSizeBytes;
  final double progress; // 0.0 to 1.0
  final double speedKBps;
  final int remainingSeconds;
  final int completedChunks;
  final int totalChunks;
  final int activeCheckIndex; // 0, 1, 2
  final VoidCallback onCancel;

  const FileUploadingView({
    super.key,
    required this.fileName,
    required this.fileSizeFormatted,
    this.fileSizeBytes = 2400000,
    required this.progress,
    this.speedKBps = 820.0,
    this.remainingSeconds = 3,
    this.completedChunks = 412,
    this.totalChunks = 528,
    this.activeCheckIndex = 2,
    required this.onCancel,
  });

  @override
  State<FileUploadingView> createState() => _FileUploadingViewState();
}

class _FileUploadingViewState extends State<FileUploadingView>
    with TickerProviderStateMixin {
  late AnimationController _waveController;
  late AnimationController _spinController;

  @override
  void initState() {
    super.initState();
    _waveController = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 2000),
    )..repeat();

    _spinController = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 1200),
    )..repeat();
  }

  @override
  void dispose() {
    _waveController.dispose();
    _spinController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final percentInt = (widget.progress * 100).clamp(0, 100).toInt();
    final transferredBytes = (widget.fileSizeBytes * widget.progress.clamp(0.01, 1.0)).round();
    final transferredMB = (transferredBytes / (1024 * 1024)).toStringAsFixed(2);
    final ext = widget.fileName.split('.').last.toUpperCase();

    return Column(
      crossAxisAlignment: CrossAxisAlignment.center,
      children: [
        const SizedBox(height: 12),

        // Headline & Subtitle
        const Text(
          'ارفع بياناتك وابدأ رحلة التحليل الذكي',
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
          'ارفع ملف Excel أو CSV يحتوي على بياناتك، وسيقوم StockMind AI بمعالجة الملف في الخطوة التالية.',
          textAlign: TextAlign.center,
          style: TextStyle(
            fontSize: 14,
            color: Color(0xFF475569),
            height: 1.5,
          ),
        ),

        const SizedBox(height: 28),

        // Main Card (Image 3 style)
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
                  color: Colors.black.withValues(alpha: 0.03),
                  blurRadius: 24,
                  offset: const Offset(0, 8),
                ),
              ],
            ),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.center,
              children: [
                // Animated Pulsing Cloud Upload Graphic
                AnimatedBuilder(
                  animation: _waveController,
                  builder: (context, child) {
                    final waveValue = _waveController.value;
                    return Stack(
                      alignment: Alignment.center,
                      children: [
                        // Ripple Ring
                        Container(
                          width: 80 + (waveValue * 24),
                          height: 80 + (waveValue * 24),
                          decoration: BoxDecoration(
                            shape: BoxShape.circle,
                            border: Border.all(
                              color: const Color(0xFF10B981).withValues(alpha: (1.0 - waveValue) * 0.4),
                              width: 2,
                            ),
                          ),
                        ),
                        // Inner circle
                        Container(
                          width: 76,
                          height: 76,
                          decoration: const BoxDecoration(
                            color: Color(0xFFF0FDF4),
                            shape: BoxShape.circle,
                          ),
                          child: const Center(
                            child: Icon(
                              Icons.cloud_upload_outlined,
                              size: 38,
                              color: Color(0xFF0F766E),
                            ),
                          ),
                        ),
                      ],
                    );
                  },
                ),

                const SizedBox(height: 20),

                // Title & Subtitle
                const Text(
                  'جاري رفع الملف...',
                  style: TextStyle(
                    fontSize: 20,
                    fontWeight: FontWeight.w800,
                    color: Color(0xFF0F172A),
                  ),
                ),
                const SizedBox(height: 6),
                const Text(
                  'يتم الآن نقل حزم البيانات المشفرة إلى الخادم الآمن عبر بروتوكول TLS 1.3',
                  textAlign: TextAlign.center,
                  style: TextStyle(
                    fontSize: 12.5,
                    color: Color(0xFF64748B),
                  ),
                ),

                const SizedBox(height: 28),

                // File Progress Container
                Container(
                  padding: const EdgeInsets.all(20),
                  decoration: BoxDecoration(
                    color: const Color(0xFFF8FAFC),
                    borderRadius: BorderRadius.circular(18),
                    border: Border.all(color: const Color(0xFFE2E8F0)),
                  ),
                  child: Column(
                    children: [
                      // File row with %
                      Row(
                        mainAxisAlignment: MainAxisAlignment.spaceBetween,
                        children: [
                          // Left: 81%
                          Text(
                            '$percentInt%',
                            style: const TextStyle(
                              fontSize: 22,
                              fontWeight: FontWeight.w900,
                              color: Color(0xFF0F766E),
                            ),
                          ),

                          // Right: File info
                          Row(
                            mainAxisSize: MainAxisSize.min,
                            children: [
                              Column(
                                crossAxisAlignment: CrossAxisAlignment.end,
                                children: [
                                  Row(
                                    mainAxisSize: MainAxisSize.min,
                                    children: [
                                      Container(
                                        padding: const EdgeInsets.symmetric(horizontal: 6, vertical: 2),
                                        decoration: BoxDecoration(
                                          color: const Color(0xFFE2E8F0),
                                          borderRadius: BorderRadius.circular(4),
                                        ),
                                        child: Text(
                                          ext,
                                          style: const TextStyle(
                                            fontSize: 9.5,
                                            fontWeight: FontWeight.bold,
                                            color: Color(0xFF475569),
                                          ),
                                        ),
                                      ),
                                      const SizedBox(width: 8),
                                      Text(
                                        widget.fileName,
                                        style: const TextStyle(
                                          fontSize: 14,
                                          fontWeight: FontWeight.w800,
                                          color: Color(0xFF0F172A),
                                        ),
                                      ),
                                    ],
                                  ),
                                  const SizedBox(height: 3),
                                  Text(
                                    '(تم نقل $transferredMB MB) من ${widget.fileSizeFormatted}',
                                    style: const TextStyle(
                                      fontSize: 11,
                                      color: Color(0xFF64748B),
                                    ),
                                  ),
                                ],
                              ),
                              const SizedBox(width: 12),
                              Container(
                                width: 38,
                                height: 38,
                                decoration: BoxDecoration(
                                  color: const Color(0xFFDCFCE7),
                                  borderRadius: BorderRadius.circular(8),
                                ),
                                child: const Center(
                                  child: Icon(Icons.description_outlined, color: Color(0xFF0F766E), size: 20),
                                ),
                              ),
                            ],
                          ),
                        ],
                      ),

                      const SizedBox(height: 16),

                      // Progress Bar
                      ClipRRect(
                        borderRadius: BorderRadius.circular(6),
                        child: LinearProgressIndicator(
                          value: widget.progress.clamp(0.02, 1.0),
                          minHeight: 8,
                          backgroundColor: const Color(0xFFE0F2FE),
                          valueColor: const AlwaysStoppedAnimation<Color>(Color(0xFF0F766E)),
                        ),
                      ),

                      const SizedBox(height: 18),

                      // 3 Stats in white cards
                      Row(
                        children: [
                          Expanded(
                            child: _buildUploadStatBox(
                              icon: Icons.speed_rounded,
                              title: 'سرعة النقل اللحظية',
                              value: 'KB/s ~${widget.speedKBps.toStringAsFixed(0)}',
                            ),
                          ),
                          const SizedBox(width: 12),
                          Expanded(
                            child: _buildUploadStatBox(
                              icon: Icons.access_time_rounded,
                              title: 'الوقت المتبقي المقدر',
                              value: 'حوالي ${widget.remainingSeconds} ثوانٍ',
                            ),
                          ),
                          const SizedBox(width: 12),
                          Expanded(
                            child: _buildUploadStatBox(
                              icon: Icons.inventory_2_outlined,
                              title: 'الحزم المكتملة',
                              value: '${widget.completedChunks} / ${widget.totalChunks} حزمة',
                            ),
                          ),
                        ],
                      ),
                    ],
                  ),
                ),

                const SizedBox(height: 24),

                // Security Checklist Box
                Container(
                  width: double.infinity,
                  padding: const EdgeInsets.all(18),
                  decoration: BoxDecoration(
                    color: Colors.white,
                    borderRadius: BorderRadius.circular(14),
                    border: Border.all(color: const Color(0xFFE2E8F0)),
                  ),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.end,
                    children: [
                      const Text(
                        'خطوات التجهيز الآمن | فحص جاهزية النقل والتدقيق الأولي:',
                        style: TextStyle(
                          fontSize: 12,
                          fontWeight: FontWeight.w700,
                          color: Color(0xFF475569),
                        ),
                      ),
                      const SizedBox(height: 14),

                      // Step 1: Complete
                      _buildChecklistRow(
                        title: 'فحص بنية التنسيق والأعمدة (Headers Validation)',
                        statusText: 'مكتمل',
                        isComplete: true,
                        isInProgress: false,
                      ),
                      const SizedBox(height: 10),

                      // Step 2: Complete
                      _buildChecklistRow(
                        title: 'التحقق من ترميز النصوص (UTF-8 Compatibility)',
                        statusText: 'مكتمل',
                        isComplete: true,
                        isInProgress: false,
                      ),
                      const SizedBox(height: 10),

                      // Step 3: In Progress
                      _buildChecklistRow(
                        title: 'تدفق الحزم الآمن (TLS Transmission)',
                        statusText: 'جاري التنفيذ...',
                        isComplete: false,
                        isInProgress: true,
                      ),
                    ],
                  ),
                ),

                const SizedBox(height: 24),

                // Card Footer (Cancel & Encrypted Connection)
                Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    // Right: Encrypted
                    Row(
                      mainAxisSize: MainAxisSize.min,
                      children: const [
                        Icon(Icons.lock_outline_rounded, size: 14, color: Color(0xFF10B981)),
                        SizedBox(width: 6),
                        Text(
                          'اتصال مشفر بتمرير مباشر من طرف إلى طرف',
                          style: TextStyle(
                            fontSize: 11.5,
                            color: Color(0xFF64748B),
                            fontWeight: FontWeight.w500,
                          ),
                        ),
                      ],
                    ),

                    // Left: Cancel
                    TextButton.icon(
                      onPressed: widget.onCancel,
                      style: TextButton.styleFrom(
                        foregroundColor: const Color(0xFF64748B),
                        padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
                      ),
                      icon: const Icon(Icons.close_rounded, size: 16),
                      label: const Text(
                        'إلغاء الرفع',
                        style: TextStyle(fontSize: 12, fontWeight: FontWeight.w600),
                      ),
                    ),
                  ],
                ),
              ],
            ),
          ),
        ),

        const SizedBox(height: 24),

        // Bottom Security Pills (Matching Image 3)
        Row(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            _buildBottomPill(Icons.shield_outlined, 'مطابقة بروتوكولات حوكمة FinTech'),
            const SizedBox(width: 14),
            _buildBottomPill(Icons.shield_outlined, 'حماية البيانات أثناء النقل (In-Transit Protection)'),
          ],
        ),

        const SizedBox(height: 32),
      ],
    );
  }

  Widget _buildUploadStatBox({
    required IconData icon,
    required String title,
    required String value,
  }) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 10),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(10),
        border: Border.all(color: const Color(0xFFE2E8F0)),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.end,
        children: [
          Text(
            title,
            style: const TextStyle(fontSize: 10, color: Color(0xFF64748B)),
          ),
          const SizedBox(height: 4),
          Row(
            mainAxisAlignment: MainAxisAlignment.end,
            children: [
              Text(
                value,
                style: const TextStyle(
                  fontSize: 12,
                  fontWeight: FontWeight.w800,
                  color: Color(0xFF0F172A),
                ),
              ),
              const SizedBox(width: 6),
              Icon(icon, size: 14, color: const Color(0xFF0F766E)),
            ],
          ),
        ],
      ),
    );
  }

  Widget _buildChecklistRow({
    required String title,
    required String statusText,
    required bool isComplete,
    required bool isInProgress,
  }) {
    return Row(
      mainAxisAlignment: MainAxisAlignment.spaceBetween,
      children: [
        // Status Badge
        Row(
          mainAxisSize: MainAxisSize.min,
          children: [
            if (isInProgress) ...[
              RotationTransition(
                turns: _spinController,
                child: const Icon(Icons.sync_rounded, size: 14, color: Color(0xFF0F766E)),
              ),
              const SizedBox(width: 5),
              Text(
                statusText,
                style: const TextStyle(
                  fontSize: 11,
                  fontWeight: FontWeight.w600,
                  color: Color(0xFF0F766E),
                ),
              ),
            ] else ...[
              const Icon(Icons.check_circle_rounded, size: 16, color: Color(0xFF10B981)),
              const SizedBox(width: 5),
              Text(
                statusText,
                style: const TextStyle(
                  fontSize: 11,
                  fontWeight: FontWeight.w600,
                  color: Color(0xFF059669),
                ),
              ),
            ],
          ],
        ),

        // Title
        Text(
          title,
          style: const TextStyle(
            fontSize: 12,
            color: Color(0xFF1E293B),
            fontWeight: FontWeight.w500,
          ),
        ),
      ],
    );
  }

  Widget _buildBottomPill(IconData icon, String text) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 6),
      decoration: BoxDecoration(
        color: const Color(0xFFF1F5F9),
        borderRadius: BorderRadius.circular(20),
        border: Border.all(color: const Color(0xFFE2E8F0)),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          Text(
            text,
            style: const TextStyle(
              fontSize: 11.5,
              fontWeight: FontWeight.w600,
              color: Color(0xFF475569),
            ),
          ),
          const SizedBox(width: 6),
          Icon(icon, size: 14, color: const Color(0xFF0F766E)),
        ],
      ),
    );
  }
}
