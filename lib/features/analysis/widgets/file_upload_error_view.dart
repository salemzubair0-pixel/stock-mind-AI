import 'package:flutter/material.dart';

class FileUploadErrorView extends StatefulWidget {
  final String fileName;
  final String fileSizeFormatted;
  final int fileSizeBytes;
  final int totalChunks;
  final String errorMessage;
  final String errorCode;
  final int stoppedPercentage;
  final int timeoutSeconds;
  final int lostPackets;
  final VoidCallback onRetry;
  final VoidCallback onPickAnotherFile;
  final VoidCallback? onAnalyzeLocally;

  const FileUploadErrorView({
    super.key,
    required this.fileName,
    required this.fileSizeFormatted,
    this.fileSizeBytes = 2457600,
    this.totalChunks = 50,
    this.errorMessage =
        'انقطع الاتصال أثناء نقل حزم البيانات، أو أن صيغة الملف تالفة. لم يتم حفظ أي بيانات، يرجى المحاولة مرة أخرى.',
    this.errorCode = 'ERR_UPLOAD_TIMEOUT',
    this.stoppedPercentage = 68,
    this.timeoutSeconds = 45,
    this.lostPackets = 3,
    required this.onRetry,
    required this.onPickAnotherFile,
    this.onAnalyzeLocally,
  });

  @override
  State<FileUploadErrorView> createState() => _FileUploadErrorViewState();
}

class _FileUploadErrorViewState extends State<FileUploadErrorView>
    with SingleTickerProviderStateMixin {
  late AnimationController _pulseController;
  late Animation<double> _pulseAnimation;

  int get _stoppedChunk => (widget.totalChunks * (widget.stoppedPercentage / 100.0)).round().clamp(1, widget.totalChunks);

  String get _remainingMB {
    final rem = (widget.fileSizeBytes * (1.0 - (widget.stoppedPercentage / 100.0))) / (1024 * 1024);
    return rem > 0 ? rem.toStringAsFixed(2) : '0.00';
  }

  @override
  void initState() {
    super.initState();
    _pulseController = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 1400),
    )..repeat(reverse: true);

    _pulseAnimation = Tween<double>(begin: 0.85, end: 1.05).animate(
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
    return Column(
      crossAxisAlignment: CrossAxisAlignment.center,
      children: [
        const SizedBox(height: 12),

        // 1. Top Badge: محرك النقل الفائق للبيانات المالية
        Container(
          padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 6),
          decoration: BoxDecoration(
            color: const Color(0xFFEFF6FF),
            borderRadius: BorderRadius.circular(20),
            border: Border.all(color: const Color(0xFFDBEAFE)),
          ),
          child: Row(
            mainAxisSize: MainAxisSize.min,
            children: const [
              Icon(Icons.bolt_rounded, size: 14, color: Color(0xFF2563EB)),
              SizedBox(width: 8),
              Text(
                'محرك النقل الفائق للبيانات المالية',
                style: TextStyle(
                  fontSize: 12,
                  fontWeight: FontWeight.w700,
                  color: Color(0xFF1E40AF),
                ),
              ),
            ],
          ),
        ),

        const SizedBox(height: 14),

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

        // 2. 2-Column Layout (Matching Image 2)
        LayoutBuilder(
          builder: (context, constraints) {
            final isDesktop = constraints.maxWidth >= 850;

            final mainErrorCard = _buildMainErrorCard();
            final sidebar = _buildSidebar();

            if (isDesktop) {
              return Row(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  // Left Column: Sidebar Cards
                  Expanded(
                    flex: 3,
                    child: sidebar,
                  ),

                  const SizedBox(width: 24),

                  // Right Column: Main Error Card
                  Expanded(
                    flex: 5,
                    child: mainErrorCard,
                  ),
                ],
              );
            } else {
              return Column(
                children: [
                  mainErrorCard,
                  const SizedBox(height: 20),
                  sidebar,
                ],
              );
            }
          },
        ),

        const SizedBox(height: 28),

        // 3. Bottom Security Notice & Filters Bar
        Container(
          padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 14),
          decoration: BoxDecoration(
            color: Colors.white,
            borderRadius: BorderRadius.circular(16),
            border: Border.all(color: const Color(0xFFE2E8F0)),
          ),
          child: Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              // Left: Filter Tag Pills
              Row(
                mainAxisSize: MainAxisSize.min,
                children: [
                  _buildFilterPill('XLSX (Office 365)'),
                  const SizedBox(width: 8),
                  _buildFilterPill('CSV (UTF-8)'),
                  const SizedBox(width: 8),
                  _buildFilterPill('Max: 50MB'),
                ],
              ),

              // Right: Security Note
              Row(
                mainAxisSize: MainAxisSize.min,
                children: const [
                  Text(
                    'معايير أمان البيانات المالية الصارمة: لا يتم تخزين الملفات الجزئية التالفة في خوادمنا؛ تُمسح تلقائياً عند انقطاع الرفع.',
                    style: TextStyle(
                      fontSize: 11.5,
                      color: Color(0xFF64748B),
                    ),
                  ),
                  SizedBox(width: 8),
                  Icon(Icons.shield_outlined, size: 16, color: Color(0xFF0F766E)),
                ],
              ),
            ],
          ),
        ),

        const SizedBox(height: 32),
      ],
    );
  }

  Widget _buildMainErrorCard() {
    return Container(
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
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          // Red top accent border
          Container(
            height: 4,
            decoration: const BoxDecoration(
              color: Color(0xFFDC2626),
              borderRadius: BorderRadius.only(
                topLeft: Radius.circular(24),
                topRight: Radius.circular(24),
              ),
            ),
          ),

          Padding(
            padding: const EdgeInsets.all(32),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.center,
              children: [
                // Pulsing Red Exclamation Circle
                ScaleTransition(
                  scale: _pulseAnimation,
                  child: Container(
                    width: 76,
                    height: 76,
                    decoration: const BoxDecoration(
                      color: Color(0xFFFEE2E2),
                      shape: BoxShape.circle,
                    ),
                    child: const Center(
                      child: Text(
                        '!',
                        style: TextStyle(
                          fontSize: 40,
                          fontWeight: FontWeight.w900,
                          color: Color(0xFFDC2626),
                        ),
                      ),
                    ),
                  ),
                ),

                const SizedBox(height: 18),

                // Headline
                const Text(
                  'تعذر رفع الملف',
                  style: TextStyle(
                    fontSize: 22,
                    fontWeight: FontWeight.w800,
                    color: Color(0xFF0F172A),
                  ),
                ),
                const SizedBox(height: 6),
                Text(
                  widget.errorMessage,
                  textAlign: TextAlign.center,
                  style: const TextStyle(
                    fontSize: 12.5,
                    color: Color(0xFF64748B),
                    height: 1.5,
                  ),
                ),

                const SizedBox(height: 22),

                // File Box with Red Error Theme
                Container(
                  padding: const EdgeInsets.all(18),
                  decoration: BoxDecoration(
                    color: const Color(0xFFFEF2F2),
                    borderRadius: BorderRadius.circular(16),
                    border: Border.all(color: const Color(0xFFFECACA)),
                  ),
                  child: Column(
                    children: [
                      // Top Row
                      Row(
                        mainAxisAlignment: MainAxisAlignment.spaceBetween,
                        children: [
                          // Left: Red Badge ERR_UPLOAD_TIMEOUT
                          Container(
                            padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
                            decoration: BoxDecoration(
                              color: const Color(0xFFDC2626),
                              borderRadius: BorderRadius.circular(16),
                            ),
                            child: Row(
                              mainAxisSize: MainAxisSize.min,
                              children: [
                                Text(
                                  'فشل الرفع (رمز: ${widget.errorCode})',
                                  style: const TextStyle(
                                    fontSize: 11,
                                    fontWeight: FontWeight.w700,
                                    color: Colors.white,
                                  ),
                                ),
                                const SizedBox(width: 5),
                                const Icon(Icons.warning_amber_rounded, size: 13, color: Colors.white),
                              ],
                            ),
                          ),

                          // Right: File name
                          Row(
                            mainAxisSize: MainAxisSize.min,
                            children: [
                              Column(
                                crossAxisAlignment: CrossAxisAlignment.end,
                                children: [
                                  Text(
                                    widget.fileName,
                                    style: const TextStyle(
                                      fontSize: 14,
                                      fontWeight: FontWeight.w800,
                                      color: Color(0xFF0F172A),
                                    ),
                                  ),
                                  const SizedBox(height: 2),
                                  Text(
                                    'جدول بيانات مالي ${widget.fileSizeFormatted} • ${widget.fileName.toLowerCase().endsWith('.csv') ? 'CSV' : 'Excel'}',
                                    style: const TextStyle(
                                      fontSize: 11,
                                      color: Color(0xFF64748B),
                                    ),
                                  ),
                                ],
                              ),
                              const SizedBox(width: 10),
                              Container(
                                width: 36,
                                height: 36,
                                decoration: BoxDecoration(
                                  color: Colors.white,
                                  borderRadius: BorderRadius.circular(8),
                                  border: Border.all(color: const Color(0xFFFCA5A5)),
                                ),
                                child: const Center(
                                  child: Icon(Icons.description_outlined, color: Color(0xFFDC2626), size: 20),
                                ),
                              ),
                            ],
                          ),
                        ],
                      ),

                      const SizedBox(height: 14),

                      // Red Progress Bar at stopped percentage
                      ClipRRect(
                        borderRadius: BorderRadius.circular(4),
                        child: LinearProgressIndicator(
                          value: (widget.stoppedPercentage / 100.0).clamp(0.1, 0.95),
                          minHeight: 6,
                          backgroundColor: const Color(0xFFDBEAFE),
                          valueColor: const AlwaysStoppedAnimation<Color>(Color(0xFFDC2626)),
                        ),
                      ),

                      const SizedBox(height: 10),

                      // Stoppage metrics
                      Row(
                        mainAxisAlignment: MainAxisAlignment.spaceBetween,
                        children: [
                          Text(
                            'المتبقي التقريبي: MB $_remainingMB',
                            style: const TextStyle(fontSize: 10.5, color: Color(0xFF64748B)),
                          ),
                          const Text(
                            'السرعة عند الانقطاع: KB/s 0.00',
                            style: TextStyle(fontSize: 10.5, color: Color(0xFF64748B)),
                          ),
                          Row(
                            mainAxisSize: MainAxisSize.min,
                            children: [
                              Text(
                                'توقف التدفق عند الشريحة $_stoppedChunk',
                                style: const TextStyle(
                                  fontSize: 10.5,
                                  fontWeight: FontWeight.w700,
                                  color: Color(0xFFDC2626),
                                ),
                              ),
                              const SizedBox(width: 4),
                              const Icon(Icons.pause_circle_outline_rounded, size: 12, color: Color(0xFFDC2626)),
                            ],
                          ),
                        ],
                      ),
                    ],
                  ),
                ),

                const SizedBox(height: 22),

                // Action Buttons Row
                Row(
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: [
                    // Secondary: اختيار ملف آخر
                    OutlinedButton.icon(
                      onPressed: widget.onPickAnotherFile,
                      style: OutlinedButton.styleFrom(
                        backgroundColor: const Color(0xFFEFF6FF),
                        foregroundColor: const Color(0xFF1E40AF),
                        side: const BorderSide(color: Color(0xFFBFDBFE)),
                        padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 14),
                        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(10)),
                      ),
                      icon: const Icon(Icons.folder_open_rounded, size: 16),
                      label: const Text(
                        'اختيار ملف آخر',
                        style: TextStyle(fontSize: 13, fontWeight: FontWeight.w700),
                      ),
                    ),

                    const SizedBox(width: 14),

                    // Primary: إعادة المحاولة
                    ElevatedButton.icon(
                      onPressed: widget.onRetry,
                      style: ElevatedButton.styleFrom(
                        backgroundColor: const Color(0xFF0F766E),
                        foregroundColor: Colors.white,
                        padding: const EdgeInsets.symmetric(horizontal: 28, vertical: 14),
                        elevation: 0,
                        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(10)),
                      ),
                      icon: const Icon(Icons.refresh_rounded, size: 16),
                      label: const Text(
                        'إعادة المحاولة',
                        style: TextStyle(fontSize: 14, fontWeight: FontWeight.w800),
                      ),
                    ),
                  ],
                ),

                const SizedBox(height: 24),

                // Troubleshooting Box
                Container(
                  width: double.infinity,
                  padding: const EdgeInsets.all(18),
                  decoration: BoxDecoration(
                    color: const Color(0xFFF8FAFC),
                    borderRadius: BorderRadius.circular(14),
                    border: Border.all(color: const Color(0xFFE2E8F0)),
                  ),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.end,
                    children: [
                      Row(
                        mainAxisAlignment: MainAxisAlignment.end,
                        children: const [
                          Text(
                            'إرشادات حل المشكلة السريعة',
                            style: TextStyle(
                              fontSize: 12.5,
                              fontWeight: FontWeight.w800,
                              color: Color(0xFF0F172A),
                            ),
                          ),
                          SizedBox(width: 6),
                          Icon(Icons.checklist_rounded, size: 16, color: Color(0xFF0F766E)),
                        ],
                      ),
                      const SizedBox(height: 12),
                      _buildTroubleshootItem(
                        icon: Icons.wifi_rounded,
                        text: 'التأكد من استقرار شبكة الإنترنت وسرعة الاتصال لتفادي انتهاء مهلة الخادم.',
                      ),
                      const SizedBox(height: 8),
                      _buildTroubleshootItem(
                        icon: Icons.lock_outline_rounded,
                        text: 'التحقق من عدم حماية الملف بكلمة مرور أو تشفيره بواسطة برامج طرف ثالث قبل الإرسال.',
                      ),
                      const SizedBox(height: 8),
                      _buildTroubleshootItem(
                        icon: Icons.verified_outlined,
                        text: 'التأكد من سلامة صيغة الملف (.xlsx, .xls, .csv) وعدم تجاوز حجمه 50 ميجابايت.',
                      ),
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

  Widget _buildSidebar() {
    return Column(
      children: [
        // Card 1: خوادم الاستقبال والتجميع
        Container(
          padding: const EdgeInsets.all(20),
          decoration: BoxDecoration(
            color: Colors.white,
            borderRadius: BorderRadius.circular(18),
            border: Border.all(color: const Color(0xFFE2E8F0)),
            boxShadow: [
              BoxShadow(
                color: Colors.black.withValues(alpha: 0.02),
                blurRadius: 10,
                offset: const Offset(0, 3),
              ),
            ],
          ),
          child: Column(
            children: [
              // Header
              Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  Container(
                    padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 3),
                    decoration: BoxDecoration(
                      color: const Color(0xFFFEE2E2),
                      borderRadius: BorderRadius.circular(6),
                    ),
                    child: const Text(
                      'Unstable',
                      style: TextStyle(
                        fontSize: 10.5,
                        fontWeight: FontWeight.bold,
                        color: Color(0xFFDC2626),
                      ),
                    ),
                  ),
                  Row(
                    mainAxisSize: MainAxisSize.min,
                    children: const [
                      Text(
                        'خوادم الاستقبال والتجميع',
                        style: TextStyle(
                          fontSize: 13,
                          fontWeight: FontWeight.w800,
                          color: Color(0xFF0F172A),
                        ),
                      ),
                      SizedBox(width: 6),
                      Icon(Icons.dns_outlined, size: 16, color: Color(0xFF0F766E)),
                    ],
                  ),
                ],
              ),
              const SizedBox(height: 14),

              // Server rows
              _buildServerRow(
                label: 'الخادم الأساسي (الرياض - KSA1)',
                value: 'Timeout 504',
                isRed: true,
              ),
              const Divider(color: Color(0xFFF1F5F9), height: 16),
              _buildServerRow(
                label: 'بروتوكول الأمان TLS 1.3',
                value: 'نشط bit-256',
                isGreen: true,
              ),
              const Divider(color: Color(0xFFF1F5F9), height: 16),
              _buildServerRow(
                label: 'معدل نقل المقاطع (Chunks)',
                value: '$_stoppedChunk / ${widget.totalChunks} Chunks',
              ),
            ],
          ),
        ),

        const SizedBox(height: 18),

        // Card 2: الذكاء الاصطناعي في الانتظار
        Container(
          padding: const EdgeInsets.all(20),
          decoration: BoxDecoration(
            color: Colors.white,
            borderRadius: BorderRadius.circular(18),
            border: Border.all(color: const Color(0xFFE2E8F0)),
            boxShadow: [
              BoxShadow(
                color: Colors.black.withValues(alpha: 0.02),
                blurRadius: 10,
                offset: const Offset(0, 3),
              ),
            ],
          ),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.end,
            children: [
              Row(
                mainAxisAlignment: MainAxisAlignment.end,
                children: const [
                  Text(
                    'الذكاء الاصطناعي في الانتظار',
                    style: TextStyle(
                      fontSize: 13,
                      fontWeight: FontWeight.w800,
                      color: Color(0xFF0F172A),
                    ),
                  ),
                  SizedBox(width: 8),
                  Icon(Icons.memory_rounded, size: 16, color: Color(0xFF0F766E)),
                ],
              ),
              const SizedBox(height: 8),
              const Text(
                'تمت تهيئة نماذج تقييم المحافظ والمخاطر. بمجرد اكتمال نقل الملف، سيقوم النظام باستخراج 48 مؤشراً كمياً بصورة فورية.',
                textAlign: TextAlign.right,
                style: TextStyle(
                  fontSize: 11.5,
                  color: Color(0xFF64748B),
                  height: 1.5,
                ),
              ),
              const SizedBox(height: 10),
              Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: const [
                  Text(
                    'v4.8-Quant',
                    style: TextStyle(
                      fontSize: 11,
                      fontWeight: FontWeight.bold,
                      color: Color(0xFF0F766E),
                    ),
                  ),
                  Text(
                    'النسخة الاستدلالية',
                    style: TextStyle(fontSize: 11, color: Color(0xFF94A3B8)),
                  ),
                ],
              ),
            ],
          ),
        ),

        const SizedBox(height: 18),

        // Card 3: هل تواجه مشكلة متكررة؟
        Container(
          padding: const EdgeInsets.all(18),
          decoration: BoxDecoration(
            color: Colors.white,
            borderRadius: BorderRadius.circular(18),
            border: Border.all(color: const Color(0xFFE2E8F0)),
            boxShadow: [
              BoxShadow(
                color: Colors.black.withValues(alpha: 0.02),
                blurRadius: 10,
                offset: const Offset(0, 3),
              ),
            ],
          ),
          child: Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Container(
                width: 36,
                height: 36,
                decoration: BoxDecoration(
                  color: const Color(0xFFEFF6FF),
                  borderRadius: BorderRadius.circular(10),
                ),
                child: const Center(
                  child: Icon(Icons.support_agent_rounded, color: Color(0xFF2563EB), size: 20),
                ),
              ),
              Column(
                crossAxisAlignment: CrossAxisAlignment.end,
                children: const [
                  Text(
                    'هل تواجه مشكلة متكررة؟',
                    style: TextStyle(
                      fontSize: 13,
                      fontWeight: FontWeight.w800,
                      color: Color(0xFF0F172A),
                    ),
                  ),
                  SizedBox(height: 2),
                  Text(
                    'تواصل مباشرة مع مهندس الدعم الفني الكمي',
                    style: TextStyle(
                      fontSize: 11,
                      color: Color(0xFF64748B),
                    ),
                  ),
                ],
              ),
            ],
          ),
        ),
      ],
    );
  }

  Widget _buildServerRow({
    required String label,
    required String value,
    bool isRed = false,
    bool isGreen = false,
  }) {
    return Row(
      mainAxisAlignment: MainAxisAlignment.spaceBetween,
      children: [
        if (isRed)
          Container(
            padding: const EdgeInsets.symmetric(horizontal: 6, vertical: 2),
            decoration: BoxDecoration(
              color: const Color(0xFFFEE2E2),
              borderRadius: BorderRadius.circular(4),
            ),
            child: Text(
              value,
              style: const TextStyle(
                fontSize: 10.5,
                fontWeight: FontWeight.bold,
                color: Color(0xFFDC2626),
              ),
            ),
          )
        else if (isGreen)
          Text(
            value,
            style: const TextStyle(
              fontSize: 11,
              fontWeight: FontWeight.w700,
              color: Color(0xFF059669),
            ),
          )
        else
          Text(
            value,
            style: const TextStyle(
              fontSize: 11,
              fontWeight: FontWeight.w600,
              color: Color(0xFF0F172A),
            ),
          ),
        Text(
          label,
          style: const TextStyle(fontSize: 11, color: Color(0xFF64748B)),
        ),
      ],
    );
  }

  Widget _buildTroubleshootItem({required IconData icon, required String text}) {
    return Row(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Expanded(
          child: Text(
            text,
            textAlign: TextAlign.right,
            style: const TextStyle(
              fontSize: 11.5,
              color: Color(0xFF475569),
              height: 1.45,
            ),
          ),
        ),
        const SizedBox(width: 8),
        Icon(icon, size: 14, color: const Color(0xFF0F766E)),
      ],
    );
  }

  Widget _buildFilterPill(String text) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
      decoration: BoxDecoration(
        color: const Color(0xFFF1F5F9),
        borderRadius: BorderRadius.circular(12),
      ),
      child: Text(
        text,
        style: const TextStyle(
          fontSize: 11,
          fontWeight: FontWeight.w600,
          color: Color(0xFF475569),
        ),
      ),
    );
  }
}
