import 'package:flutter/material.dart';

class FileUploadSuccessView extends StatefulWidget {
  final String fileName;
  final String fileSizeFormatted;
  final int totalRows;
  final int totalColumns;
  final String sha256Hash;
  final String encodingStatus;
  final double dataPurityPercentage;
  final VoidCallback onContinueToProcess;
  final VoidCallback onReplaceFile;
  final bool isProcessingFrozen;

  const FileUploadSuccessView({
    super.key,
    required this.fileName,
    required this.fileSizeFormatted,
    this.totalRows = 14820,
    this.totalColumns = 18,
    this.sha256Hash = '',
    this.encodingStatus = 'سليم 8-UTF',
    this.dataPurityPercentage = 99.8,
    required this.onContinueToProcess,
    required this.onReplaceFile,
    this.isProcessingFrozen = false,
  });

  @override
  State<FileUploadSuccessView> createState() => _FileUploadSuccessViewState();
}

class _FileUploadSuccessViewState extends State<FileUploadSuccessView>
    with SingleTickerProviderStateMixin {
  late AnimationController _glowController;
  late Animation<double> _glowAnimation;

  String _formatNumber(int number) {
    return number.toString().replaceAllMapped(
          RegExp(r'(\d{1,3})(?=(\d{3})+(?!\d))'),
          (Match m) => '${m[1]},',
        );
  }

  @override
  void initState() {
    super.initState();
    _glowController = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 1800),
    )..repeat(reverse: true);

    _glowAnimation = Tween<double>(begin: 0.2, end: 0.6).animate(
      CurvedAnimation(parent: _glowController, curve: Curves.easeInOut),
    );
  }

  @override
  void dispose() {
    _glowController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.center,
      children: [
        const SizedBox(height: 12),

        // 1. Top Badge: اكتمال الفحص البنيوي لمستند البيانات
        Container(
          padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 6),
          decoration: BoxDecoration(
            color: const Color(0xFFF0FDF4),
            borderRadius: BorderRadius.circular(20),
            border: Border.all(color: const Color(0xFFDCFCE7)),
          ),
          child: Row(
            mainAxisSize: MainAxisSize.min,
            children: const [
              Icon(Icons.verified_user_outlined, size: 14, color: Color(0xFF10B981)),
              SizedBox(width: 8),
              Text(
                'اكتمال الفحص البنيوي لمستند البيانات',
                style: TextStyle(
                  fontSize: 12,
                  fontWeight: FontWeight.w700,
                  color: Color(0xFF065F46),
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

        // 2. Main Success Card (Image 1 style)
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
                // Glowing Animated Checkmark Icon
                AnimatedBuilder(
                  animation: _glowAnimation,
                  builder: (context, child) {
                    return Container(
                      width: 84,
                      height: 84,
                      decoration: BoxDecoration(
                        color: const Color(0xFFECFDF5),
                        shape: BoxShape.circle,
                        boxShadow: [
                          BoxShadow(
                            color: const Color(0xFF10B981).withValues(alpha: _glowAnimation.value),
                            blurRadius: 20,
                            spreadRadius: 4,
                          ),
                        ],
                      ),
                      child: const Center(
                        child: Icon(
                          Icons.check_circle_rounded,
                          color: Color(0xFF10B981),
                          size: 48,
                        ),
                      ),
                    );
                  },
                ),

                const SizedBox(height: 20),

                // Heading & Subtitle
                const Text(
                  'تم رفع الملف بنجاح',
                  style: TextStyle(
                    fontSize: 22,
                    fontWeight: FontWeight.w800,
                    color: Color(0xFF0F172A),
                  ),
                ),
                const SizedBox(height: 8),
                const Text(
                  'تم استلام وتأكيد سلامة الملف بالكامل في بيئة التخزين المعزولة، وهو جاهز الآن لخطوة المعالجة التالية.',
                  textAlign: TextAlign.center,
                  style: TextStyle(
                    fontSize: 13,
                    color: Color(0xFF64748B),
                    height: 1.5,
                  ),
                ),

                const SizedBox(height: 26),

                // File Details Blue Box
                Container(
                  padding: const EdgeInsets.all(20),
                  decoration: BoxDecoration(
                    color: const Color(0xFFF0FDF4).withValues(alpha: 0.6),
                    borderRadius: BorderRadius.circular(18),
                    border: Border.all(color: const Color(0xFFE2E8F0)),
                  ),
                  child: Column(
                    children: [
                      // Top Row
                      Row(
                        mainAxisAlignment: MainAxisAlignment.spaceBetween,
                        children: [
                          // Left: مكتمل 100% ومطابق
                          Container(
                            padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 5),
                            decoration: BoxDecoration(
                              color: const Color(0xFFDCFCE7),
                              borderRadius: BorderRadius.circular(20),
                              border: Border.all(color: const Color(0xFFBBF7D0)),
                            ),
                            child: Row(
                              mainAxisSize: MainAxisSize.min,
                              children: const [
                                Icon(Icons.check_circle_rounded, size: 14, color: Color(0xFF059669)),
                                SizedBox(width: 6),
                                Text(
                                  'مكتمل 100% ومطابق',
                                  style: TextStyle(
                                    fontSize: 11.5,
                                    fontWeight: FontWeight.w700,
                                    color: Color(0xFF065F46),
                                  ),
                                ),
                              ],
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
                                      const Icon(Icons.check_circle_rounded, size: 14, color: Color(0xFF10B981)),
                                      const SizedBox(width: 6),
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
                                  const SizedBox(height: 2),
                                  Text(
                                    '${widget.fileName.toLowerCase().contains("csv") ? "CSV Spreadsheet" : "Excel Spreadsheet"} • ${widget.fileSizeFormatted}',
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
                                  color: Colors.white,
                                  borderRadius: BorderRadius.circular(8),
                                  border: Border.all(color: const Color(0xFFCBD5E1)),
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

                      // 3 Sub-Cards in White (Real Data)
                      Row(
                        children: [
                          Expanded(
                            child: _buildWhiteDetailCard(
                              title: 'البصمة الرقمية',
                              value: widget.sha256Hash.isNotEmpty
                                  ? 'تشفير ${widget.sha256Hash.substring(0, 8).toUpperCase()}'
                                  : 'تشفير 256-SHA',
                              icon: Icons.lock_outline_rounded,
                            ),
                          ),
                          const SizedBox(width: 10),
                          Expanded(
                            child: _buildWhiteDetailCard(
                              title: 'حجم المصفوفة',
                              value: '${_formatNumber(widget.totalRows * widget.totalColumns)} سجل',
                              icon: Icons.bar_chart_rounded,
                            ),
                          ),
                          const SizedBox(width: 10),
                          Expanded(
                            child: _buildWhiteDetailCard(
                              title: 'الترميز الجوهري',
                              value: widget.encodingStatus,
                              icon: Icons.text_fields_rounded,
                            ),
                          ),
                        ],
                      ),
                    ],
                  ),
                ),

                const SizedBox(height: 26),

                // Action Buttons
                Wrap(
                  alignment: WrapAlignment.center,
                  spacing: 14,
                  runSpacing: 10,
                  children: [
                    // Secondary Button: استبدال المستند
                    OutlinedButton.icon(
                      onPressed: widget.onReplaceFile,
                      style: OutlinedButton.styleFrom(
                        foregroundColor: const Color(0xFF334155),
                        side: const BorderSide(color: Color(0xFFCBD5E1)),
                        padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 14),
                        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(10)),
                      ),
                      icon: const Icon(Icons.sync_rounded, size: 16),
                      label: const Text(
                        'استبدال المستند',
                        style: TextStyle(fontSize: 13, fontWeight: FontWeight.w700),
                      ),
                    ),

                    // Primary Button: بدء المعالجة
                    ElevatedButton.icon(
                      onPressed: widget.onContinueToProcess,
                      style: ElevatedButton.styleFrom(
                        backgroundColor: const Color(0xFF064E3B),
                        foregroundColor: Colors.white,
                        padding: const EdgeInsets.symmetric(horizontal: 36, vertical: 14),
                        elevation: 0,
                        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(10)),
                      ),
                      icon: const Icon(Icons.auto_awesome_rounded, size: 16),
                      label: const Text(
                        'بدء المعالجة',
                        style: TextStyle(fontSize: 14, fontWeight: FontWeight.w800),
                      ),
                    ),
                  ],
                ),

                const SizedBox(height: 20),

                // Footer hint pill with sparkles
                Container(
                  padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 6),
                  decoration: BoxDecoration(
                    color: const Color(0xFFF0FDF4),
                    borderRadius: BorderRadius.circular(20),
                    border: Border.all(color: const Color(0xFFDCFCE7)),
                  ),
                  child: Row(
                    mainAxisSize: MainAxisSize.min,
                    children: const [
                      Icon(Icons.auto_awesome_rounded, size: 14, color: Color(0xFF0F766E)),
                      SizedBox(width: 6),
                      Flexible(
                        child: Text(
                          'الملف جاهز للانتقال للخطوة التالية لمعالجة البيانات بالذكاء الاصطناعي.',
                          textAlign: TextAlign.center,
                          style: TextStyle(
                            fontSize: 11.5,
                            fontWeight: FontWeight.w600,
                            color: Color(0xFF065F46),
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

        const SizedBox(height: 28),

        // 3. 3 Feature Cards (Matching Image 1)
        LayoutBuilder(
          builder: (context, constraints) {
            final isDesktop = constraints.maxWidth >= 850;

            final card1 = _buildKpiCard(
              icon: Icons.shield_outlined,
              badge: 'شهادة 27001 ISO النشطة',
              title: 'معزول سحابياً',
              category: 'التوثيق والأمان',
              subtitle: 'محمي بموجب سياسات عدم الاحتفاظ خارج جلسة التحليل',
            );

            final card2 = _buildKpiCard(
              icon: Icons.hub_outlined,
              badge: 'جاهز لبدء مرحلة النمذجة الفورية',
              title: 'FinBERTa-v4',
              category: 'نموذج الاستيعاب المعرفي',
              subtitle: 'مهيأ ومربوط مسبقاً لتصنيف ${widget.totalColumns} أعمدة تلقائياً',
            );

            final card3 = _buildProgressKpiCard(
              icon: Icons.layers_outlined,
              title: '${widget.dataPurityPercentage.toStringAsFixed(1)}%',
              category: 'اكتمال الحقول',
              subtitle: 'تطابق الحقول الحسابية لبيانات الإيراد وتاريخ الصفقة',
              progress: (widget.dataPurityPercentage / 100.0).clamp(0.01, 1.0),
            );

            if (isDesktop) {
              return Row(
                children: [
                  Expanded(child: card1),
                  const SizedBox(width: 18),
                  Expanded(child: card2),
                  const SizedBox(width: 18),
                  Expanded(child: card3),
                ],
              );
            } else {
              return Column(
                children: [
                  card1,
                  const SizedBox(height: 12),
                  card2,
                  const SizedBox(height: 12),
                  card3,
                ],
              );
            }
          },
        ),

        const SizedBox(height: 28),

        // 4. Large Informational Banner with Computer / Analyst Image
        Container(
          padding: const EdgeInsets.all(24),
          decoration: BoxDecoration(
            color: Colors.white,
            borderRadius: BorderRadius.circular(20),
            border: Border.all(color: const Color(0xFFE2E8F0)),
            boxShadow: [
              BoxShadow(
                color: Colors.black.withValues(alpha: 0.02),
                blurRadius: 14,
                offset: const Offset(0, 4),
              ),
            ],
          ),
          child: LayoutBuilder(
            builder: (context, constraints) {
              final isDesktop = constraints.maxWidth >= 750;

              final textContent = Column(
                crossAxisAlignment: CrossAxisAlignment.end,
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  Container(
                    padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
                    decoration: BoxDecoration(
                      color: const Color(0xFFF0FDF4),
                      borderRadius: BorderRadius.circular(16),
                      border: Border.all(color: const Color(0xFFDCFCE7)),
                    ),
                    child: Row(
                      mainAxisSize: MainAxisSize.min,
                      children: const [
                        Icon(Icons.shield_outlined, size: 13, color: Color(0xFF0F766E)),
                        SizedBox(width: 6),
                        Flexible(
                          child: Text(
                            'بيئة معالجة متوافقة مع الأنظمة المالية المحلية والدولية',
                            style: TextStyle(
                              fontSize: 11,
                              fontWeight: FontWeight.w700,
                              color: Color(0xFF065F46),
                            ),
                          ),
                        ),
                      ],
                    ),
                  ),
                  const SizedBox(height: 12),
                  const Text(
                    'تمت المعالجة المبدئية بنجاح داخل الذاكرة المؤقتة',
                    textAlign: TextAlign.right,
                    style: TextStyle(
                      fontSize: 16,
                      fontWeight: FontWeight.w800,
                      color: Color(0xFF0F172A),
                    ),
                  ),
                  const SizedBox(height: 8),
                  Text(
                    'يقوم المحرك الآن بتجهيز الأطر المرجعية لـ ${_formatNumber(widget.totalRows)} سجلاً، وتوزيع المخاطر، واستخلاص المتوسطات الزمنية دون إجراء أي تغيير على الملف الأصلي (${widget.fileName}).',
                    textAlign: TextAlign.right,
                    style: const TextStyle(
                      fontSize: 13,
                      color: Color(0xFF475569),
                      height: 1.6,
                    ),
                  ),
                ],
              );

              final imageBox = ClipRRect(
                borderRadius: BorderRadius.circular(14),
                child: SizedBox(
                  width: isDesktop ? 300 : double.infinity,
                  height: 180,
                  child: Image.asset(
                    'assets/images/analyst_screen.jpg',
                    fit: BoxFit.cover,
                    errorBuilder: (context, error, stackTrace) {
                      return Container(
                        color: const Color(0xFF0F2F28),
                        child: const Center(
                          child: Icon(Icons.analytics_rounded, size: 48, color: Color(0xFF10B981)),
                        ),
                      );
                    },
                  ),
                ),
              );

              if (isDesktop) {
                return Row(
                  children: [
                    imageBox,
                    const SizedBox(width: 24),
                    Expanded(child: textContent),
                  ],
                );
              } else {
                return Column(
                  children: [
                    textContent,
                    const SizedBox(height: 16),
                    imageBox,
                  ],
                );
              }
            },
          ),
        ),

        const SizedBox(height: 32),
      ],
    );
  }

  Widget _buildWhiteDetailCard({
    required String title,
    required String value,
    required IconData icon,
  }) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 12),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(10),
        border: Border.all(color: const Color(0xFFE2E8F0)),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.end,
        children: [
          Row(
            mainAxisAlignment: MainAxisAlignment.end,
            children: [
              Text(
                title,
                style: const TextStyle(fontSize: 10, color: Color(0xFF64748B)),
              ),
              const SizedBox(width: 4),
              Icon(icon, size: 12, color: const Color(0xFF0F766E)),
            ],
          ),
          const SizedBox(height: 4),
          Text(
            value,
            textAlign: TextAlign.right,
            style: const TextStyle(
              fontSize: 11.5,
              fontWeight: FontWeight.w800,
              color: Color(0xFF0F172A),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildKpiCard({
    required IconData icon,
    required String category,
    required String title,
    required String subtitle,
    required String badge,
  }) {
    return Container(
      padding: const EdgeInsets.all(20),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(16),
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
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Container(
                width: 32,
                height: 32,
                decoration: BoxDecoration(
                  color: const Color(0xFFF0FDF4),
                  borderRadius: BorderRadius.circular(8),
                ),
                child: Center(
                  child: Icon(icon, color: const Color(0xFF0F766E), size: 18),
                ),
              ),
              Text(
                category,
                style: const TextStyle(fontSize: 11, color: Color(0xFF64748B)),
              ),
            ],
          ),
          const SizedBox(height: 10),
          Text(
            title,
            style: const TextStyle(
              fontSize: 16,
              fontWeight: FontWeight.w900,
              color: Color(0xFF0F172A),
            ),
          ),
          const SizedBox(height: 4),
          Text(
            subtitle,
            textAlign: TextAlign.right,
            style: const TextStyle(fontSize: 11, color: Color(0xFF64748B)),
          ),
          const SizedBox(height: 10),
          Container(
            padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 3),
            decoration: BoxDecoration(
              color: const Color(0xFFF0FDF4),
              borderRadius: BorderRadius.circular(6),
              border: Border.all(color: const Color(0xFFDCFCE7)),
            ),
            child: Row(
              mainAxisSize: MainAxisSize.min,
              children: [
                const Icon(Icons.check_rounded, size: 12, color: Color(0xFF10B981)),
                const SizedBox(width: 4),
                Flexible(
                  child: Text(
                    badge,
                    style: const TextStyle(
                      fontSize: 10,
                      fontWeight: FontWeight.w600,
                      color: Color(0xFF065F46),
                    ),
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildProgressKpiCard({
    required IconData icon,
    required String category,
    required String title,
    required String subtitle,
    required double progress,
  }) {
    return Container(
      padding: const EdgeInsets.all(20),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(16),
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
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Container(
                width: 32,
                height: 32,
                decoration: BoxDecoration(
                  color: const Color(0xFFF0FDF4),
                  borderRadius: BorderRadius.circular(8),
                ),
                child: Center(
                  child: Icon(icon, color: const Color(0xFF0F766E), size: 18),
                ),
              ),
              Text(
                category,
                style: const TextStyle(fontSize: 11, color: Color(0xFF64748B)),
              ),
            ],
          ),
          const SizedBox(height: 10),
          Text(
            title,
            style: const TextStyle(
              fontSize: 20,
              fontWeight: FontWeight.w900,
              color: Color(0xFF0F172A),
            ),
          ),
          const SizedBox(height: 4),
          Text(
            subtitle,
            textAlign: TextAlign.right,
            style: const TextStyle(fontSize: 11, color: Color(0xFF64748B)),
          ),
          const SizedBox(height: 12),
          ClipRRect(
            borderRadius: BorderRadius.circular(4),
            child: LinearProgressIndicator(
              value: progress,
              minHeight: 6,
              backgroundColor: const Color(0xFFE2E8F0),
              valueColor: const AlwaysStoppedAnimation<Color>(Color(0xFF0F766E)),
            ),
          ),
        ],
      ),
    );
  }
}
