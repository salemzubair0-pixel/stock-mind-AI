import 'package:flutter/material.dart';

class AiAnalysisLogicCard extends StatelessWidget {
  const AiAnalysisLogicCard({super.key});

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.all(20),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(18),
        border: Border.all(color: const Color(0xFFE5EEFF), width: 1),
        boxShadow: [
          BoxShadow(
            color: const Color(0xFF0F172A).withValues(alpha: 0.025),
            blurRadius: 10,
            offset: const Offset(0, 2),
          ),
        ],
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          // Header
          Row(
            children: [
              Container(
                width: 36,
                height: 36,
                decoration: BoxDecoration(
                  color: const Color(0xFF005C55).withValues(alpha: 0.1),
                  borderRadius: BorderRadius.circular(10),
                ),
                child: const Icon(
                  Icons.psychology_alt_outlined,
                  size: 20,
                  color: Color(0xFF005C55),
                ),
              ),
              const SizedBox(width: 12),
              const Expanded(
                child: Text(
                  'كيف يكتشف النظام هذه الأنماط؟',
                  style: TextStyle(
                    fontSize: 14,
                    fontWeight: FontWeight.bold,
                    color: Color(0xFF0B1C30),
                  ),
                ),
              ),
            ],
          ),
          const SizedBox(height: 10),

          // Body
          const Text(
            'تعتمد خوارزميات StockMind AI على المقاطعة اللحظية بين سجل العمليات اليومية ونقاط إعادة الطلب الديناميكية وتطبيق اختبارات الشذوذ الإحصائي (IQR & Z-Score).',
            style: TextStyle(
              fontSize: 12,
              color: Color(0xFF495167),
              height: 1.55,
            ),
          ),
          const SizedBox(height: 12),

          // Observational Bounds Box
          Container(
            padding: const EdgeInsets.all(12),
            decoration: BoxDecoration(
              color: const Color(0xFFEFF4FF),
              borderRadius: BorderRadius.circular(12),
            ),
            child: const Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Row(
                  children: [
                    Icon(
                      Icons.shield_outlined,
                      size: 15,
                      color: Color(0xFF005C55),
                    ),
                    SizedBox(width: 6),
                    Expanded(
                      child: Text(
                        'الضمانة التفسيرية (Observational Bounds)',
                        style: TextStyle(
                          fontSize: 11,
                          fontWeight: FontWeight.bold,
                          color: Color(0xFF0B1C30),
                        ),
                      ),
                    ),
                  ],
                ),
                SizedBox(height: 5),
                Text(
                  'جميع التوصيات استرشادية مصممة لمساندة القرار الإداري ولا تنفذ أي عمليات شراء أو تعديل تسعير دون مصادقة المعتمد المخول في النظام.',
                  style: TextStyle(
                    fontSize: 11,
                    color: Color(0xFF495167),
                    height: 1.5,
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}
