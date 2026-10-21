import 'package:flutter/material.dart';
import '../../../core/theme/app_theme.dart';

class DiagnosticsSidebar extends StatelessWidget {
  const DiagnosticsSidebar({super.key});

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        // Card 1: Server Status
        // Container(
        //   padding: const EdgeInsets.all(18),
        //   decoration: BoxDecoration(
        //     color: AppTheme.surface,
        //     borderRadius: BorderRadius.circular(16),
        //     border: Border.all(color: AppTheme.border),
        //   ),
        //   child: Column(
        //     crossAxisAlignment: CrossAxisAlignment.start,
        //     children: [
        //       Row(
        //         mainAxisAlignment: MainAxisAlignment.spaceBetween,
        //         children: [
        //           Container(
        //             padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 3),
        //             decoration: BoxDecoration(
        //               color: const Color(0xFFFEE2E2),
        //               borderRadius: BorderRadius.circular(6),
        //             ),
        //             child: const Text(
        //               'Unstable',
        //               style: TextStyle(
        //                 fontSize: 10,
        //                 fontWeight: FontWeight.bold,
        //                 color: AppTheme.error,
        //               ),
        //             ),
        //           ),
        //           const Row(
        //             children: [
        //               Icon(Icons.dns_outlined, size: 16, color: AppTheme.textSecondary),
        //               SizedBox(width: 6),
        //               Text(
        //                 'خوادم الاستقبال والتجميع',
        //                 style: TextStyle(
        //                   fontSize: 12,
        //                   fontWeight: FontWeight.bold,
        //                   color: AppTheme.textPrimary,
        //                 ),
        //               ),
        //             ],
        //           ),
        //         ],
        //       ),
        //       const SizedBox(height: 14),
        //       // Server rows
        //       _buildServerRow('الخادم الأساسي (الرياض - KSA1)', 'Timeout 504', isError: true),
        //       const Divider(height: 14),
        //       _buildServerRow('بروتوكول الأمان TLS 1.3', 'نشط bit-256', isError: false),
        //       const Divider(height: 14),
        //       _buildServerRow('معدل نقل المقاطع (Chunks)', '34 / 50', isError: false),
        //     ],
        //   ),
        // ),
        // const SizedBox(height: 16),

        // Card 2: AI Status
        // Container(
        //   padding: const EdgeInsets.all(18),
        //   decoration: BoxDecoration(
        //     color: const Color(0xFFEFF6FF).withValues(alpha: 0.6),
        //     borderRadius: BorderRadius.circular(16),
        //     border: Border.all(color: const Color(0xFFBFDBFE)),
        //   ),
        //   child: Column(
        //     crossAxisAlignment: CrossAxisAlignment.start,
        //     children: [
        //       const Row(
        //         children: [
        //           Icon(
        //             Icons.psychology_outlined,
        //             size: 18,
        //             color: Color(0xFF1D4ED8),
        //           ),
        //           SizedBox(width: 8),
        //           Text(
        //             'الذكاء الاصطناعي في الانتظار',
        //             style: TextStyle(
        //               fontSize: 12,
        //               fontWeight: FontWeight.bold,
        //               color: Color(0xFF1E3A8A),
        //             ),
        //           ),
        //         ],
        //       ),
        //       const SizedBox(height: 8),
        //       const Text(
        //         'تمت تهيئة نماذج تقييم المحافظ والمخاطر. بمجرد اكتمال نقل الملف، سيقوم النظام باستخراج 48 مؤشراً كمياً بصورة فورية.',
        //         style: TextStyle(
        //           fontSize: 11,
        //           color: Color(0xFF1E40AF),
        //           height: 1.4,
        //         ),
        //       ),
        //       const SizedBox(height: 12),
        //       Row(
        //         mainAxisAlignment: MainAxisAlignment.spaceBetween,
        //         children: [
        //           const Text(
        //             'النسخة الاستدلالية',
        //             style: TextStyle(fontSize: 10, color: Color(0xFF3B82F6)),
        //           ),
        //           Container(
        //             padding: const EdgeInsets.symmetric(
        //               horizontal: 8,
        //               vertical: 2,
        //             ),
        //             decoration: BoxDecoration(
        //               color: Colors.white,
        //               borderRadius: BorderRadius.circular(6),
        //               border: Border.all(color: const Color(0xFF93C5FD)),
        //             ),
        //             child: const Text(
        //               'v4.8-Quant',
        //               style: TextStyle(
        //                 fontSize: 10,
        //                 fontWeight: FontWeight.bold,
        //                 color: Color(0xFF1D4ED8),
        //               ),
        //             ),
        //           ),
        //         ],
        //       ),
        //     ],
        //   ),
        // ),
        // const SizedBox(height: 16),

        // Card 3: Support Contact Card
        Container(
          padding: const EdgeInsets.all(16),
          decoration: BoxDecoration(
            color: AppTheme.surface,
            borderRadius: BorderRadius.circular(16),
            border: Border.all(color: AppTheme.border),
          ),
          child: Row(
            children: [
              Container(
                width: 38,
                height: 38,
                decoration: BoxDecoration(
                  color: const Color(0xFFEFF6FF),
                  borderRadius: BorderRadius.circular(10),
                ),
                child: const Icon(
                  Icons.support_agent,
                  color: Color(0xFF2563EB),
                  size: 22,
                ),
              ),
              const SizedBox(width: 12),
              const Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      'هل تواجه مشكلة متكررة؟',
                      style: TextStyle(
                        fontSize: 12,
                        fontWeight: FontWeight.bold,
                        color: AppTheme.textPrimary,
                      ),
                    ),
                    Text(
                      'تواصل مباشرة مع مهندس الدعم الفني',
                      style: TextStyle(
                        fontSize: 10,
                        color: AppTheme.textSecondary,
                      ),
                    ),
                  ],
                ),
              ),
            ],
          ),
        ),
      ],
    );
  }

  // Widget _buildServerRow(String label, String val, {required bool isError}) {
  //   return Row(
  //     mainAxisAlignment: MainAxisAlignment.spaceBetween,
  //     children: [
  //       Text(
  //         val,
  //         style: TextStyle(
  //           fontSize: 11,
  //           fontWeight: FontWeight.bold,
  //           color: isError ? AppTheme.error : AppTheme.primaryDark,
  //         ),
  //       ),
  //       Text(
  //         label,
  //         style: const TextStyle(fontSize: 11, color: AppTheme.textSecondary),
  //       ),
  //     ],
  //   );
  // }
}
