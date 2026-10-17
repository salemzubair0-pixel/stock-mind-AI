import 'dart:async';
import 'package:flutter/material.dart';
import 'package:desktop_drop/desktop_drop.dart';
import '../../../core/services/device_file_scanner.dart';

class UploadDropzoneCard extends StatefulWidget {
  final VoidCallback onPickFile;
  final VoidCallback onTrySampleData;
  final VoidCallback? onScanFiles;
  final List<DiscoveredFileItem> discoveredFiles;
  final void Function(DiscoveredFileItem file, {bool autoAnalyze})? onSelectDiscoveredFile;
  final FutureOr<void> Function(List<int> bytes, String fileName, {bool autoAnalyze})? onFileDropped;
  final bool isBackendOnline;
  final String backendStatusText;

  const UploadDropzoneCard({
    super.key,
    required this.onPickFile,
    required this.onTrySampleData,
    this.onScanFiles,
    this.discoveredFiles = const [],
    this.onSelectDiscoveredFile,
    this.onFileDropped,
    this.isBackendOnline = false,
    this.backendStatusText = 'جاهز للربط',
  });

  @override
  State<UploadDropzoneCard> createState() => _UploadDropzoneCardState();
}

class _UploadDropzoneCardState extends State<UploadDropzoneCard> {
  bool _isDraggingOver = false;
  bool _isHoveringDropzone = false;

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.center,
      children: [
        const SizedBox(height: 12),

        // 1. Center Headline & Subtitle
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

        // 2. Main Dropzone Card (Image 5 style)
        Center(
          child: Container(
            constraints: const BoxConstraints(maxWidth: 680),
            padding: const EdgeInsets.symmetric(horizontal: 40, vertical: 48),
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
            child: DropTarget(
              onDragEntered: (details) => setState(() => _isDraggingOver = true),
              onDragExited: (details) => setState(() => _isDraggingOver = false),
              onDragDone: (details) async {
                setState(() => _isDraggingOver = false);
                if (details.files.isNotEmpty) {
                  final file = details.files.first;
                  final bytes = await file.readAsBytes();
                  widget.onFileDropped?.call(bytes, file.name, autoAnalyze: false);
                }
              },
              child: MouseRegion(
                onEnter: (_) => setState(() => _isHoveringDropzone = true),
                onExit: (_) => setState(() => _isHoveringDropzone = false),
                cursor: SystemMouseCursors.click,
                child: GestureDetector(
                  onTap: widget.onPickFile,
                  child: AnimatedContainer(
                    duration: const Duration(milliseconds: 250),
                    curve: Curves.easeOut,
                    padding: const EdgeInsets.symmetric(horizontal: 24, vertical: 32),
                    decoration: BoxDecoration(
                      color: _isDraggingOver
                          ? const Color(0xFFECFDF5)
                          : (_isHoveringDropzone ? const Color(0xFFF8FAFC) : Colors.transparent),
                      borderRadius: BorderRadius.circular(16),
                      border: Border.all(
                        color: _isDraggingOver
                            ? const Color(0xFF10B981)
                            : (_isHoveringDropzone ? const Color(0xFF94A3B8) : const Color(0xFFCBD5E1)),
                        width: _isDraggingOver ? 2 : 1.2,
                        strokeAlign: BorderSide.strokeAlignCenter,
                      ),
                    ),
                    child: Column(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        // Cloud Upload Icon with Green Plus Badge
                        Stack(
                          clipBehavior: Clip.none,
                          children: [
                            Container(
                              width: 80,
                              height: 80,
                              decoration: BoxDecoration(
                                color: const Color(0xFFF1F5F9),
                                shape: BoxShape.circle,
                                border: Border.all(
                                  color: const Color(0xFFE2E8F0),
                                  width: 1.5,
                                ),
                              ),
                              child: const Center(
                                child: Icon(
                                  Icons.cloud_upload_outlined,
                                  size: 38,
                                  color: Color(0xFF0F766E),
                                ),
                              ),
                            ),
                            Positioned(
                              bottom: -2,
                              left: -2,
                              child: Container(
                                width: 24,
                                height: 24,
                                decoration: const BoxDecoration(
                                  color: Color(0xFF10B981),
                                  shape: BoxShape.circle,
                                ),
                                child: const Center(
                                  child: Icon(
                                    Icons.add_rounded,
                                    size: 17,
                                    color: Colors.white,
                                  ),
                                ),
                              ),
                            ),
                          ],
                        ),

                        const SizedBox(height: 20),

                        // Text: اسحب الملف وأفلته هنا
                        Text(
                          _isDraggingOver ? 'أفلت الملف الآن للبدء 🚀' : 'اسحب الملف وأفلته هنا',
                          style: TextStyle(
                            fontSize: 18,
                            fontWeight: FontWeight.w800,
                            color: _isDraggingOver ? const Color(0xFF059669) : const Color(0xFF0F172A),
                          ),
                        ),
                        const SizedBox(height: 6),
                        const Text(
                          'أو اختر ملفاً من جهازك',
                          style: TextStyle(
                            fontSize: 13,
                            color: Color(0xFF64748B),
                            fontWeight: FontWeight.w500,
                          ),
                        ),

                        const SizedBox(height: 20),

                        // Teal Button: "اختيار الملف"
                        ElevatedButton.icon(
                          onPressed: widget.onPickFile,
                          style: ElevatedButton.styleFrom(
                            backgroundColor: const Color(0xFF064E3B),
                            foregroundColor: Colors.white,
                            padding: const EdgeInsets.symmetric(horizontal: 28, vertical: 14),
                            elevation: 0,
                            shape: RoundedRectangleBorder(
                              borderRadius: BorderRadius.circular(10),
                            ),
                          ),
                          icon: const Icon(Icons.folder_open_rounded, size: 18),
                          label: const Text(
                            'اختيار الملف',
                            style: TextStyle(
                              fontSize: 14,
                              fontWeight: FontWeight.w700,
                            ),
                          ),
                        ),

                        const SizedBox(height: 24),

                        // Formats Note
                        Row(
                          mainAxisAlignment: MainAxisAlignment.center,
                          children: const [
                            Icon(Icons.description_outlined, size: 16, color: Color(0xFF64748B)),
                            SizedBox(width: 6),
                            Text(
                              'صيغ الملفات المعتمدة: Excel (.xlsx, .xls) و CSV (.csv)',
                              style: TextStyle(
                                fontSize: 12,
                                color: Color(0xFF475569),
                                fontWeight: FontWeight.w600,
                              ),
                            ),
                          ],
                        ),

                        const SizedBox(height: 10),

                        // Pill: لا يشترط قالب محدد للملف
                        Container(
                          padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 4),
                          decoration: BoxDecoration(
                            color: const Color(0xFFF0FDF4),
                            borderRadius: BorderRadius.circular(20),
                            border: Border.all(color: const Color(0xFFDCFCE7)),
                          ),
                          child: Row(
                            mainAxisSize: MainAxisSize.min,
                            children: const [
                              Icon(Icons.check_circle_rounded, size: 14, color: Color(0xFF10B981)),
                              SizedBox(width: 6),
                              Text(
                                'لا يشترط قالب محدد للملف.',
                                style: TextStyle(
                                  fontSize: 11.5,
                                  color: Color(0xFF065F46),
                                  fontWeight: FontWeight.w600,
                                ),
                              ),
                            ],
                          ),
                        ),

                        const SizedBox(height: 12),

                        // Sample Demo Data Clickable Link
                        MouseRegion(
                          cursor: SystemMouseCursors.click,
                          child: GestureDetector(
                            onTap: widget.onTrySampleData,
                            child: const Text(
                              'أو جرب نموذج بيانات تجريبي جاهز (sales_data.xlsx)',
                              style: TextStyle(
                                fontSize: 12,
                                fontWeight: FontWeight.w600,
                                color: Color(0xFF0F766E),
                                decoration: TextDecoration.underline,
                              ),
                            ),
                          ),
                        ),
                      ],
                    ),
                  ),
                ),
              ),
            ),
          ),
        ),

        const SizedBox(height: 40),

        // 3. 3 Feature Cards in a row (Matching Image 5)
        LayoutBuilder(
          builder: (context, constraints) {
            final isDesktop = constraints.maxWidth >= 850;

            final card1 = _buildFeatureCard(
              icon: Icons.shield_outlined,
              title: 'أمان مصرفي وتشفير تام',
              description:
                  'حماية البيانات محلياً وخادمياً وفق أرفع معايير التشفير المصرفي AES-256 وضوابط الهيئة الوطنية NDMO.',
            );

            final card2 = _buildFeatureCard(
              icon: Icons.auto_awesome_rounded,
              title: 'استكشاف تلقائي للأعمدة',
              description:
                  'تعرف ذاتي دقيق على أسماء الحقول والمؤشرات المحاسبية دون الحاجة إلى ترتيب مسبق أو جهد يدوي.',
            );

            final card3 = _buildFeatureCard(
              icon: Icons.bolt_rounded,
              title: 'معالجة سريعة وفورية',
              description:
                  'جاهزية فورية لنقل الأصول والبيانات تمهيداً لتحليل الذكاء الاصطناعي الاستباقي في المرحلة اللاحقة.',
            );

            if (isDesktop) {
              return Row(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Expanded(child: card1),
                  const SizedBox(width: 20),
                  Expanded(child: card2),
                  const SizedBox(width: 20),
                  Expanded(child: card3),
                ],
              );
            } else {
              return Column(
                children: [
                  card1,
                  const SizedBox(height: 14),
                  card2,
                  const SizedBox(height: 14),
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

  Widget _buildFeatureCard({
    required IconData icon,
    required String title,
    required String description,
  }) {
    return Container(
      padding: const EdgeInsets.all(22),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(18),
        border: Border.all(color: const Color(0xFFE2E8F0), width: 1.2),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withValues(alpha: 0.02),
            blurRadius: 12,
            offset: const Offset(0, 4),
          ),
        ],
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.end,
        children: [
          Container(
            width: 40,
            height: 40,
            decoration: BoxDecoration(
              color: const Color(0xFFF0FDF4),
              borderRadius: BorderRadius.circular(10),
            ),
            child: Center(
              child: Icon(
                icon,
                color: const Color(0xFF0F766E),
                size: 22,
              ),
            ),
          ),
          const SizedBox(height: 14),
          Text(
            title,
            textAlign: TextAlign.right,
            style: const TextStyle(
              fontSize: 15,
              fontWeight: FontWeight.w800,
              color: Color(0xFF0F172A),
            ),
          ),
          const SizedBox(height: 8),
          Text(
            description,
            textAlign: TextAlign.right,
            style: const TextStyle(
              fontSize: 12.5,
              color: Color(0xFF64748B),
              height: 1.6,
            ),
          ),
        ],
      ),
    );
  }
}
