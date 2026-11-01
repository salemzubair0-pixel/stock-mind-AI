import 'package:flutter/material.dart';

class AlertsHeaderBanner extends StatelessWidget {
  final String fileName;
  final String analysisDate;
  final bool hasAnalysis;

  const AlertsHeaderBanner({
    super.key,
    required this.fileName,
    required this.analysisDate,
    this.hasAnalysis = true,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.symmetric(horizontal: 22, vertical: 21),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(20),
        border: Border.all(color: const Color(0xFFE5EEFF)),
        boxShadow: [
          BoxShadow(
            color: const Color(0xFF0F172A).withValues(alpha: 0.03),
            blurRadius: 14,
            offset: const Offset(0, 4),
          ),
        ],
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Wrap(
            spacing: 8,
            runSpacing: 8,
            crossAxisAlignment: WrapCrossAlignment.center,
            children: [
              _InfoPill(
                icon: Icons.description_outlined,
                text: fileName,
                background: const Color(0xFFEFF4FF),
                foreground: const Color(0xFF3E4947),
              ),
              _InfoPill(
                icon: Icons.analytics_outlined,
                text: analysisDate,
                background: const Color(0xFFEFF4FF),
                foreground: const Color(0xFF3E4947),
              ),
              _InfoPill(
                icon: hasAnalysis
                    ? Icons.check_circle_outline
                    : Icons.hourglass_empty_rounded,
                text: hasAnalysis
                    ? 'مرتبطة بنتائج التحليل'
                    : 'بانتظار نتائج التحليل',
                background: hasAnalysis
                    ? const Color(0xFFD4F8E8)
                    : const Color(0xFFFFF1D6),
                foreground: hasAnalysis
                    ? const Color(0xFF006C49)
                    : const Color(0xFF704000),
              ),
            ],
          ),
          const SizedBox(height: 14),
          const Text(
            'التنبيهات والتوصيات',
            style: TextStyle(
              fontSize: 24,
              fontWeight: FontWeight.w800,
              color: Color(0xFF0B1C30),
              letterSpacing: -0.4,
            ),
          ),
          const SizedBox(height: 6),
          const Text(
            'راجع الملاحظات التي كشفها التحليل، وافهم الأدلة والأسباب وحدود كل نتيجة قبل اتخاذ الإجراء المناسب.',
            style: TextStyle(
              fontSize: 13,
              color: Color(0xFF495167),
              height: 1.55,
            ),
          ),
        ],
      ),
    );
  }
}

class _InfoPill extends StatelessWidget {
  final IconData icon;
  final String text;
  final Color background;
  final Color foreground;

  const _InfoPill({
    required this.icon,
    required this.text,
    required this.background,
    required this.foreground,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      constraints: const BoxConstraints(maxWidth: 360),
      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 5),
      decoration: BoxDecoration(
        color: background,
        borderRadius: BorderRadius.circular(20),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          Icon(icon, size: 14, color: foreground),
          const SizedBox(width: 5),
          Flexible(
            child: Text(
              text,
              maxLines: 1,
              overflow: TextOverflow.ellipsis,
              style: TextStyle(
                fontSize: 10.5,
                fontWeight: FontWeight.w600,
                color: foreground,
              ),
            ),
          ),
        ],
      ),
    );
  }
}
