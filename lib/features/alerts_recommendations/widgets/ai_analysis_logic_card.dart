import 'package:flutter/material.dart';

class AiAnalysisLogicCard extends StatelessWidget {
  const AiAnalysisLogicCard({super.key});

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.all(18),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(18),
        border: Border.all(color: const Color(0xFFE5EEFF)),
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
              const SizedBox(width: 10),
              const Expanded(
                child: Text(
                  'كيف تُنتج هذه النتائج؟',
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
          const Text(
            'يعتمد StockMind AI في هذه الشاشة على نتائج التحليل الحسابي وقواعد الفحص التي نفذها الباك إند، مثل مقارنة اتجاه المبيعات، وفحص أحدث أرصدة المنتجات، ومراجعة انتقالات المخزون واتساق القيم.',
            style: TextStyle(
              fontSize: 12,
              color: Color(0xFF495167),
              height: 1.6,
            ),
          ),
          const SizedBox(height: 12),
          Container(
            padding: const EdgeInsets.all(12),
            decoration: BoxDecoration(
              color: const Color(0xFFEFF4FF),
              borderRadius: BorderRadius.circular(12),
            ),
            child: const Row(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Icon(Icons.info_outline_rounded,
                    size: 17, color: Color(0xFF005C55)),
                SizedBox(width: 8),
                Expanded(
                  child: Text(
                    'النتائج والتوصيات استرشادية. قد يتأثر التحليل بحقول أو حركات غير موجودة في الملف، لذلك نعرض الفحوصات غير المتاحة وحدود كل نتيجة بوضوح، ولا ننفذ عمليات شراء أو تعديل تلقائي.',
                    style: TextStyle(
                      fontSize: 11.5,
                      color: Color(0xFF495167),
                      height: 1.55,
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
}
