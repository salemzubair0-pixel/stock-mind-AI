import 'package:flutter/material.dart';

class AlertsHeaderBanner extends StatelessWidget {
  final String fileName;
  final String analysisDate;
  final VoidCallback onExportPdf;
  final VoidCallback onExportCsv;

  const AlertsHeaderBanner({
    super.key,
    this.fileName = 'sales_data.xlsx',
    this.analysisDate = '30 يونيو 2024 • 11:45 ص',
    required this.onExportPdf,
    required this.onExportCsv,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      width: double.infinity,
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(20),
        border: Border.all(color: const Color(0xFFE5EEFF), width: 1),
        boxShadow: [
          BoxShadow(
            color: const Color(0xFF0F172A).withValues(alpha: 0.03),
            blurRadius: 14,
            offset: const Offset(0, 4),
          ),
        ],
      ),
      child: ClipRRect(
        borderRadius: BorderRadius.circular(20),
        child: Stack(
          children: [
            // Soft atmospheric decorative gradients
            Positioned(
              top: -60,
              left: -60,
              child: Container(
                width: 220,
                height: 220,
                decoration: BoxDecoration(
                  shape: BoxShape.circle,
                  color: const Color(0xFF005C55).withValues(alpha: 0.05),
                ),
              ),
            ),
            Positioned(
              bottom: -60,
              right: 140,
              child: Container(
                width: 180,
                height: 180,
                decoration: BoxDecoration(
                  shape: BoxShape.circle,
                  color: const Color(0xFF6CF8BB).withValues(alpha: 0.12),
                ),
              ),
            ),

            // Content
            LayoutBuilder(
              builder: (context, constraints) {
                final isWide = constraints.maxWidth > 780;
                final bannerPadding = EdgeInsets.symmetric(
                  horizontal: isWide ? 24 : 16,
                  vertical: isWide ? 22 : 16,
                );

                final textColumn = Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    // Context badges
                            Wrap(
                              spacing: 8,
                              runSpacing: 8,
                              crossAxisAlignment: WrapCrossAlignment.center,
                              children: [
                                Container(
                                  padding: const EdgeInsets.symmetric(
                                      horizontal: 10, vertical: 4),
                                  decoration: BoxDecoration(
                                    color: const Color(0xFF005C55)
                                        .withValues(alpha: 0.08),
                                    borderRadius: BorderRadius.circular(20),
                                  ),
                                  child: const FittedBox(
                                    fit: BoxFit.scaleDown,
                                    child: Row(
                                      mainAxisSize: MainAxisSize.min,
                                      children: [
                                        Icon(
                                          Icons.psychology_outlined,
                                          size: 15,
                                          color: Color(0xFF005C55),
                                        ),
                                        SizedBox(width: 5),
                                        Text(
                                          'ذكاء اصطناعي تحليلي v2.4',
                                          style: TextStyle(
                                            fontSize: 11,
                                            fontWeight: FontWeight.bold,
                                            color: Color(0xFF005C55),
                                          ),
                                        ),
                                      ],
                                    ),
                                  ),
                                ),
                                Container(
                                  padding: const EdgeInsets.symmetric(
                                      horizontal: 10, vertical: 4),
                                  decoration: BoxDecoration(
                                    color: const Color(0xFFEFF4FF),
                                    borderRadius: BorderRadius.circular(20),
                                  ),
                                  child: FittedBox(
                                    fit: BoxFit.scaleDown,
                                    child: Row(
                                      mainAxisSize: MainAxisSize.min,
                                      children: [
                                        const Icon(
                                          Icons.description_outlined,
                                          size: 14,
                                          color: Color(0xFF006C49),
                                        ),
                                        const SizedBox(width: 5),
                                        Text(
                                          fileName,
                                          style: const TextStyle(
                                            fontSize: 11,
                                            fontWeight: FontWeight.w600,
                                            color: Color(0xFF3E4947),
                                          ),
                                        ),
                                      ],
                                    ),
                                  ),
                                ),
                                Container(
                                  padding: const EdgeInsets.symmetric(
                                      horizontal: 10, vertical: 4),
                                  decoration: BoxDecoration(
                                    color: const Color(0xFFEFF4FF),
                                    borderRadius: BorderRadius.circular(20),
                                  ),
                                  child: FittedBox(
                                    fit: BoxFit.scaleDown,
                                    child: Row(
                                      mainAxisSize: MainAxisSize.min,
                                      children: [
                                        const Icon(
                                          Icons.update_rounded,
                                          size: 14,
                                          color: Color(0xFF6E7977),
                                        ),
                                        const SizedBox(width: 5),
                                        Text(
                                          analysisDate,
                                          style: const TextStyle(
                                            fontSize: 11,
                                            fontWeight: FontWeight.w500,
                                            color: Color(0xFF3E4947),
                                          ),
                                        ),
                                      ],
                                    ),
                                  ),
                                ),
                                Container(
                                  padding: const EdgeInsets.symmetric(
                                      horizontal: 10, vertical: 4),
                                  decoration: BoxDecoration(
                                    color: const Color(0xFF6CF8BB)
                                        .withValues(alpha: 0.35),
                                    borderRadius: BorderRadius.circular(20),
                                  ),
                                  child: FittedBox(
                                    fit: BoxFit.scaleDown,
                                    child: Row(
                                      mainAxisSize: MainAxisSize.min,
                                      children: [
                                        Container(
                                          width: 7,
                                          height: 7,
                                          decoration: const BoxDecoration(
                                            shape: BoxShape.circle,
                                            color: Color(0xFF006C49),
                                          ),
                                        ),
                                        const SizedBox(width: 6),
                                        const Text(
                                          'تحليل مؤكد مكتمل',
                                          style: TextStyle(
                                            fontSize: 11,
                                            fontWeight: FontWeight.bold,
                                            color: Color(0xFF00714D),
                                          ),
                                        ),
                                      ],
                                    ),
                                  ),
                                ),
                              ],
                            ),
                            const SizedBox(height: 12),

                            // Main Title
                            const Text(
                              'التنبيهات والتوصيات الذكية',
                              style: TextStyle(
                                fontSize: 24,
                                fontWeight: FontWeight.w800,
                                color: Color(0xFF0B1C30),
                                letterSpacing: -0.5,
                              ),
                            ),
                            const SizedBox(height: 6),

                            // Subtitle
                            const Text(
                              'اكتشف أهم التغيرات في بياناتك، وافهم أسبابها العميقة بالأدلة الرقمية، وتعرّف على الإجراءات العملية ذات الأثر المباشر.',
                              style: TextStyle(
                                fontSize: 13,
                                color: Color(0xFF495167),
                                height: 1.5,
                              ),
                            ),
                          ],
                        );

                        final buttonsWrap = Wrap(
                          spacing: 10,
                          runSpacing: 10,
                          children: [
                            OutlinedButton.icon(
                              onPressed: onExportPdf,
                              icon: const Icon(
                                Icons.picture_as_pdf_outlined,
                                size: 17,
                                color: Color(0xFF0B1C30),
                              ),
                              label: const Text(
                                'تصدير تقرير التنبيهات (PDF)',
                                style: TextStyle(
                                  fontSize: 12,
                                  fontWeight: FontWeight.bold,
                                  color: Color(0xFF0B1C30),
                                ),
                              ),
                              style: OutlinedButton.styleFrom(
                                backgroundColor: const Color(0xFFEFF4FF),
                                side: const BorderSide(color: Color(0xFFDCE9FF)),
                                padding: const EdgeInsets.symmetric(
                                    horizontal: 14, vertical: 12),
                                shape: RoundedRectangleBorder(
                                  borderRadius: BorderRadius.circular(12),
                                ),
                              ),
                            ),
                            ElevatedButton.icon(
                              onPressed: onExportCsv,
                              icon: const Icon(
                                Icons.table_view_outlined,
                                size: 17,
                                color: Colors.white,
                              ),
                              label: const Text(
                                'تنزيل سجل الملاحظات (CSV)',
                                style: TextStyle(
                                  fontSize: 12,
                                  fontWeight: FontWeight.bold,
                                  color: Colors.white,
                                ),
                              ),
                              style: ElevatedButton.styleFrom(
                                backgroundColor: const Color(0xFF005C55),
                                elevation: 0,
                                padding: const EdgeInsets.symmetric(
                                    horizontal: 16, vertical: 12),
                                shape: RoundedRectangleBorder(
                                  borderRadius: BorderRadius.circular(12),
                                ),
                              ),
                            ),
                          ],
                        );

                        return Padding(
                          padding: bannerPadding,
                          child: isWide
                              ? Row(
                                  crossAxisAlignment: CrossAxisAlignment.center,
                                  mainAxisAlignment:
                                      MainAxisAlignment.spaceBetween,
                                  children: [
                                    Expanded(child: textColumn),
                                    const SizedBox(width: 20),
                                    buttonsWrap,
                                  ],
                                )
                              : Column(
                                  crossAxisAlignment: CrossAxisAlignment.start,
                                  children: [
                                    textColumn,
                                    const SizedBox(height: 18),
                                    buttonsWrap,
                                  ],
                                ),
                        );
                      },
                    ),
          ],
        ),
      ),
    );
  }
}
