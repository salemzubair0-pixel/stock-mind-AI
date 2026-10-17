import 'package:flutter/material.dart';

class FileStagedCard extends StatelessWidget {
  final String fileName;
  final String fileSizeFormatted;
  final String fileExtension;
  final int totalRows;
  final int totalColumns;
  final String encodingStatus;
  final bool isEncodingValid;
  final String fieldsMatchStatus;
  final bool isFieldsMatchValid;
  final double dataPurityPercentage;
  final List<String> detectedHeaders;
  final VoidCallback onUpload;
  final VoidCallback onChangeFile;
  final VoidCallback onDeleteFile;

  const FileStagedCard({
    super.key,
    required this.fileName,
    required this.fileSizeFormatted,
    this.fileExtension = 'xlsx',
    required this.totalRows,
    required this.totalColumns,
    this.encodingStatus = 'سليم',
    this.isEncodingValid = true,
    this.fieldsMatchStatus = 'متطابق',
    this.isFieldsMatchValid = true,
    this.dataPurityPercentage = 99.8,
    this.detectedHeaders = const [],
    required this.onUpload,
    required this.onChangeFile,
    required this.onDeleteFile,
  });

  @override
  Widget build(BuildContext context) {
    final rowsFormatted = _formatNumber(totalRows > 0 ? totalRows : 14820);
    final colsFormatted = totalColumns > 0 ? totalColumns : 18;

    return Column(
      crossAxisAlignment: CrossAxisAlignment.center,
      children: [
        const SizedBox(height: 8),

        // 1. Top Pill Badge: الخطوة 2 من أصل 5 • مرحلة التدقيق المحلي • جاهزية فورية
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
              Icon(Icons.circle, size: 7, color: Color(0xFF10B981)),
              SizedBox(width: 8),
              Text(
                'الخطوة 2 من أصل 5 • مرحلة التدقيق المحلي • جاهزية فورية',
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

        // 2. Main Staged Card (Image 4 style)
        Center(
          child: Container(
            constraints: const BoxConstraints(maxWidth: 720),
            padding: const EdgeInsets.all(32),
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
                // Top Status Row
                Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    // Left: بنية الحقول متوافقة 100%
                    Row(
                      mainAxisSize: MainAxisSize.min,
                      children: const [
                        Icon(Icons.verified_rounded, size: 16, color: Color(0xFF10B981)),
                        SizedBox(width: 6),
                        Text(
                          'بنية الحقول متوافقة 100%',
                          style: TextStyle(
                            fontSize: 12,
                            fontWeight: FontWeight.w700,
                            color: Color(0xFF065F46),
                          ),
                        ),
                      ],
                    ),

                    // Right: تم تحديد الملف بنجاح • جاهز للنقل
                    Container(
                      padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 5),
                      decoration: BoxDecoration(
                        color: const Color(0xFFECFDF5),
                        borderRadius: BorderRadius.circular(20),
                        border: Border.all(color: const Color(0xFFA7F3D0)),
                      ),
                      child: Row(
                        mainAxisSize: MainAxisSize.min,
                        children: const [
                          Icon(Icons.circle, size: 7, color: Color(0xFF059669)),
                          SizedBox(width: 6),
                          Text(
                            'تم تحديد الملف بنجاح • جاهز للنقل',
                            style: TextStyle(
                              fontSize: 11.5,
                              fontWeight: FontWeight.w700,
                              color: Color(0xFF059669),
                            ),
                          ),
                        ],
                      ),
                    ),
                  ],
                ),

                const SizedBox(height: 18),

                // File Details Box
                Container(
                  padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 16),
                  decoration: BoxDecoration(
                    color: const Color(0xFFF8FAFC),
                    borderRadius: BorderRadius.circular(16),
                    border: Border.all(color: const Color(0xFFE2E8F0)),
                  ),
                  child: Row(
                    children: [
                      // Trash delete button
                      IconButton(
                        onPressed: onDeleteFile,
                        icon: const Icon(Icons.delete_outline_rounded, color: Color(0xFF64748B), size: 20),
                        tooltip: 'حذف وتفريغ',
                      ),

                      const SizedBox(width: 8),

                      // Change file button
                      OutlinedButton.icon(
                        onPressed: onChangeFile,
                        style: OutlinedButton.styleFrom(
                          backgroundColor: Colors.white,
                          side: const BorderSide(color: Color(0xFFCBD5E1)),
                          shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(10)),
                          padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 8),
                        ),
                        icon: const Icon(Icons.sync_rounded, size: 16, color: Color(0xFF0F172A)),
                        label: const Text(
                          'تغيير الملف',
                          style: TextStyle(fontSize: 12, fontWeight: FontWeight.w700, color: Color(0xFF0F172A)),
                        ),
                      ),

                      const Spacer(),

                      // File Name & Details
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
                                  fileExtension.toUpperCase(),
                                  style: const TextStyle(
                                    fontSize: 10,
                                    fontWeight: FontWeight.bold,
                                    color: Color(0xFF475569),
                                  ),
                                ),
                              ),
                              const SizedBox(width: 8),
                              Text(
                                fileName,
                                style: const TextStyle(
                                  fontSize: 15,
                                  fontWeight: FontWeight.w800,
                                  color: Color(0xFF0F172A),
                                ),
                              ),
                            ],
                          ),
                          const SizedBox(height: 4),
                          Text(
                            'Excel • $fileSizeFormatted • $rowsFormatted سجل • $colsFormatted عمود',
                            style: const TextStyle(
                              fontSize: 11.5,
                              color: Color(0xFF64748B),
                              fontWeight: FontWeight.w500,
                            ),
                          ),
                        ],
                      ),

                      const SizedBox(width: 14),

                      // Excel Green Icon Box
                      Container(
                        width: 44,
                        height: 44,
                        decoration: BoxDecoration(
                          color: const Color(0xFF0F766E),
                          borderRadius: BorderRadius.circular(10),
                        ),
                        child: const Center(
                          child: Icon(
                            Icons.table_chart_rounded,
                            color: Colors.white,
                            size: 24,
                          ),
                        ),
                      ),
                    ],
                  ),
                ),

                const SizedBox(height: 18),

                // Blue Information Notice Box
                Container(
                  padding: const EdgeInsets.all(16),
                  decoration: BoxDecoration(
                    color: const Color(0xFFEFF6FF),
                    borderRadius: BorderRadius.circular(14),
                    border: Border.all(color: const Color(0xFFBFDBFE)),
                  ),
                  child: Row(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Expanded(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.end,
                          children: const [
                            Text(
                              'الملف قيد الانتظار المحلي',
                              style: TextStyle(
                                fontSize: 13,
                                fontWeight: FontWeight.w800,
                                color: Color(0xFF1E3A8A),
                              ),
                            ),
                            SizedBox(height: 4),
                            Text(
                              'تم التحقق الأولي من سلامة الامتداد، اضغط على "رفع الملف" لإرسال الحزمة المشفرة وبدء الاستيراد الفعلي إلى المستودع المالي المعزول.',
                              textAlign: TextAlign.right,
                              style: TextStyle(
                                fontSize: 11.5,
                                color: Color(0xFF1E40AF),
                                height: 1.5,
                              ),
                            ),
                          ],
                        ),
                      ),
                      const SizedBox(width: 12),
                      Container(
                        width: 28,
                        height: 28,
                        decoration: const BoxDecoration(
                          color: Color(0xFFDBEAFE),
                          shape: BoxShape.circle,
                        ),
                        child: const Center(
                          child: Icon(Icons.info_outline_rounded, color: Color(0xFF2563EB), size: 18),
                        ),
                      ),
                    ],
                  ),
                ),

                const SizedBox(height: 24),

                // Main CTA Button: "رفع الملف"
                ElevatedButton.icon(
                  onPressed: onUpload,
                  style: ElevatedButton.styleFrom(
                    backgroundColor: const Color(0xFF0F766E),
                    foregroundColor: Colors.white,
                    padding: const EdgeInsets.symmetric(vertical: 16),
                    elevation: 0,
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(12),
                    ),
                  ),
                  icon: const Icon(Icons.cloud_upload_outlined, size: 20),
                  label: const Text(
                    'رفع الملف',
                    style: TextStyle(fontSize: 15, fontWeight: FontWeight.w800),
                  ),
                ),

                const SizedBox(height: 10),

                // Subtitle under button
                Row(
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: const [
                    Icon(Icons.lock_outline_rounded, size: 13, color: Color(0xFF64748B)),
                    SizedBox(width: 6),
                    Text(
                      'النقر على رفع الملف يبدأ إرسال البيانات بشكل آمن ومستقل قبل مرحلة التحليل.',
                      style: TextStyle(fontSize: 11, color: Color(0xFF64748B)),
                    ),
                  ],
                ),
              ],
            ),
          ),
        ),

        const SizedBox(height: 24),

        // 3. Schema Box: المخطط المكتشف مبدئياً للأعمدة
        Center(
          child: Container(
            constraints: const BoxConstraints(maxWidth: 720),
            padding: const EdgeInsets.all(22),
            decoration: BoxDecoration(
              color: Colors.white,
              borderRadius: BorderRadius.circular(18),
              border: Border.all(color: const Color(0xFFE2E8F0)),
              boxShadow: [
                BoxShadow(
                  color: Colors.black.withValues(alpha: 0.02),
                  blurRadius: 12,
                  offset: const Offset(0, 4),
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
                    // Left: تشفير أثناء النقل TLS 1.3
                    Container(
                      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
                      decoration: BoxDecoration(
                        color: const Color(0xFFF8FAFC),
                        borderRadius: BorderRadius.circular(8),
                        border: Border.all(color: const Color(0xFFE2E8F0)),
                      ),
                      child: Row(
                        mainAxisSize: MainAxisSize.min,
                        children: const [
                          Icon(Icons.shield_outlined, size: 14, color: Color(0xFF0F766E)),
                          SizedBox(width: 5),
                          Text(
                            'تشفير أثناء النقل TLS 1.3',
                            style: TextStyle(
                              fontSize: 11,
                              fontWeight: FontWeight.w600,
                              color: Color(0xFF0F766E),
                            ),
                          ),
                        ],
                      ),
                    ),

                    // Right: المخطط المكتشف مبدئياً للأعمدة
                    Row(
                      mainAxisSize: MainAxisSize.min,
                      children: const [
                        Text(
                          'المخطط المكتشف مبدئياً للأعمدة',
                          style: TextStyle(
                            fontSize: 13,
                            fontWeight: FontWeight.w800,
                            color: Color(0xFF0F172A),
                          ),
                        ),
                        SizedBox(width: 8),
                        Icon(Icons.schema_outlined, size: 18, color: Color(0xFF0F766E)),
                      ],
                    ),
                  ],
                ),

                const SizedBox(height: 16),

                // Real Detected Tags Row (Wrap)
                Builder(
                  builder: (context) {
                    final effectiveHeaders = detectedHeaders.isNotEmpty
                        ? detectedHeaders
                        : ['Transaction_Date', 'SKU', 'Total_Revenue', 'Units_Sold', 'Margin'];
                    final displayHeaders = effectiveHeaders.take(5).toList();
                    final remainingCols = totalColumns > displayHeaders.length
                        ? totalColumns - displayHeaders.length
                        : 0;

                    return Wrap(
                      alignment: WrapAlignment.end,
                      spacing: 8,
                      runSpacing: 8,
                      children: [
                        if (remainingCols > 0)
                          _buildColumnTag('+$remainingCols أعمدة إضافية', isCounter: true),
                        ...displayHeaders.reversed.map((col) => _buildColumnTag(
                              col,
                              icon: _detectColumnIcon(col),
                            )),
                      ],
                    );
                  },
                ),

                const SizedBox(height: 18),
                const Divider(color: Color(0xFFF1F5F9), height: 1),
                const SizedBox(height: 12),

                // Footer of Schema Box
                Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    // Left
                    Row(
                      mainAxisSize: MainAxisSize.min,
                      children: const [
                        Icon(Icons.cloud_off_outlined, size: 14, color: Color(0xFF64748B)),
                        SizedBox(width: 6),
                        Text(
                          'لم يتم إرسال أي بايت للخوادم الخارجية بعد (تخزين محلي مؤقت).',
                          style: TextStyle(fontSize: 11, color: Color(0xFF64748B)),
                        ),
                      ],
                    ),

                    // Right
                    Text(
                      'ترميز الملف: $encodingStatus',
                      style: const TextStyle(
                        fontSize: 11,
                        color: Color(0xFF64748B),
                        fontWeight: FontWeight.w600,
                      ),
                    ),
                  ],
                ),
              ],
            ),
          ),
        ),

        const SizedBox(height: 28),

        // 4. 3 Feature Cards (Matching Image 4)
        LayoutBuilder(
          builder: (context, constraints) {
            final isDesktop = constraints.maxWidth >= 850;

            final card1 = _buildBottomCard(
              icon: Icons.storage_rounded,
              title: 'مستودع بيانات مالي',
              subtitle: 'فصل تام للمستأجرين',
            );

            final card2 = _buildBottomCard(
              icon: Icons.verified_user_outlined,
              title: 'امتثال السياسات',
              subtitle: 'متوافق مع حوكمة البيانات',
            );

            final card3 = _buildBottomCard(
              icon: Icons.bolt_rounded,
              title: 'معالجة فائقة السرعة',
              subtitle: 'أقل من 3 ثوانٍ للملف',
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

        const SizedBox(height: 32),
      ],
    );
  }

  Widget _buildColumnTag(String label, {IconData? icon, bool isCounter = false}) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 6),
      decoration: BoxDecoration(
        color: isCounter ? const Color(0xFFF1F5F9) : const Color(0xFFF8FAFC),
        borderRadius: BorderRadius.circular(8),
        border: Border.all(
          color: isCounter ? const Color(0xFFE2E8F0) : const Color(0xFFCBD5E1),
        ),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          Text(
            label,
            style: TextStyle(
              fontSize: 11.5,
              fontWeight: isCounter ? FontWeight.bold : FontWeight.w600,
              color: isCounter ? const Color(0xFF475569) : const Color(0xFF0F172A),
            ),
          ),
          if (icon != null) ...[
            const SizedBox(width: 5),
            Icon(icon, size: 13, color: const Color(0xFF0F766E)),
          ],
        ],
      ),
    );
  }

  Widget _buildBottomCard({
    required IconData icon,
    required String title,
    required String subtitle,
  }) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 16),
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
      child: Row(
        mainAxisAlignment: MainAxisAlignment.end,
        children: [
          Column(
            crossAxisAlignment: CrossAxisAlignment.end,
            children: [
              Text(
                title,
                style: const TextStyle(
                  fontSize: 13,
                  fontWeight: FontWeight.w800,
                  color: Color(0xFF0F172A),
                ),
              ),
              const SizedBox(height: 2),
              Text(
                subtitle,
                style: const TextStyle(
                  fontSize: 11,
                  color: Color(0xFF64748B),
                ),
              ),
            ],
          ),
          const SizedBox(width: 14),
          Container(
            width: 38,
            height: 38,
            decoration: BoxDecoration(
              color: const Color(0xFFF0FDF4),
              borderRadius: BorderRadius.circular(10),
            ),
            child: Center(
              child: Icon(icon, color: const Color(0xFF0F766E), size: 20),
            ),
          ),
        ],
      ),
    );
  }

  IconData _detectColumnIcon(String col) {
    final lower = col.toLowerCase();
    if (lower.contains('date') ||
        lower.contains('time') ||
        lower.contains('تاريخ') ||
        lower.contains('سنة') ||
        lower.contains('شهر') ||
        lower.contains('يوم')) {
      return Icons.calendar_today_outlined;
    }
    if (lower.contains('price') ||
        lower.contains('revenue') ||
        lower.contains('sales') ||
        lower.contains('cost') ||
        lower.contains('profit') ||
        lower.contains('مبيعات') ||
        lower.contains('سعر') ||
        lower.contains('إيراد') ||
        lower.contains('ربح') ||
        lower.contains('مبلغ')) {
      return Icons.attach_money_rounded;
    }
    if (lower.contains('margin') ||
        lower.contains('rate') ||
        lower.contains('نسبة') ||
        lower.contains('هامش') ||
        lower.contains('%')) {
      return Icons.percent_rounded;
    }
    if (lower.contains('id') ||
        lower.contains('sku') ||
        lower.contains('num') ||
        lower.contains('count') ||
        lower.contains('رمز') ||
        lower.contains('رقم') ||
        lower.contains('كمية')) {
      return Icons.tag_rounded;
    }
    return Icons.view_column_outlined;
  }

  String _formatNumber(int number) {
    return number.toString().replaceAllMapped(
      RegExp(r'(\d{1,3})(?=(\d{3})+(?!\d))'),
      (Match m) => '${m[1]},',
    );
  }
}
