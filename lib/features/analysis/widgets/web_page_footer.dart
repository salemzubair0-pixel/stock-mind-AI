import 'package:flutter/material.dart';

class WebPageFooter extends StatelessWidget {
  const WebPageFooter({super.key});

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(vertical: 24, horizontal: 8),
      decoration: const BoxDecoration(
        border: Border(
          top: BorderSide(color: Color(0xFFE2E8F0), width: 1),
        ),
      ),
      child: LayoutBuilder(
        builder: (context, constraints) {
          final isSmall = constraints.maxWidth < 800;

          if (isSmall) {
            return Column(
              crossAxisAlignment: CrossAxisAlignment.center,
              children: [
                _buildSecurityBadges(),
                const SizedBox(height: 14),
                _buildCopyright(),
              ],
            );
          }

          return Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              // Left in RTL: Badges and Policy Links
              _buildSecurityBadges(),

              // Right in RTL: Copyright
              _buildCopyright(),
            ],
          );
        },
      ),
    );
  }

  Widget _buildCopyright() {
    return const Text(
      'حقوق النشر © 2025 StockMind AI • ذكاء الأعمال والتحليلات المالية التنبؤية',
      style: TextStyle(
        fontSize: 12,
        color: Color(0xFF64748B),
        fontWeight: FontWeight.w500,
      ),
    );
  }

  Widget _buildSecurityBadges() {
    return Wrap(
      alignment: WrapAlignment.start,
      crossAxisAlignment: WrapCrossAlignment.center,
      spacing: 16,
      runSpacing: 8,
      children: [
        _buildTextLink('سياسة الخصوصية'),
        _buildTextLink('شروط الاستخدام'),
        _buildPillBadge(
          icon: Icons.verified_user_outlined,
          text: 'ISO 27001 Certified',
          color: const Color(0xFF0F766E),
          bg: const Color(0xFFF0FDF4),
          border: const Color(0xFFBBF7D0),
        ),
        _buildPillBadge(
          icon: Icons.lock_outline_rounded,
          text: 'تشفير آمن بنكي bit AES-256',
          color: const Color(0xFF0F766E),
          bg: const Color(0xFFF0FDF4),
          border: const Color(0xFFBBF7D0),
        ),
      ],
    );
  }

  Widget _buildTextLink(String text) {
    return MouseRegion(
      cursor: SystemMouseCursors.click,
      child: Text(
        text,
        style: const TextStyle(
          fontSize: 12,
          color: Color(0xFF64748B),
          fontWeight: FontWeight.w500,
          decoration: TextDecoration.underline,
          decorationColor: Color(0xFFCBD5E1),
        ),
      ),
    );
  }

  Widget _buildPillBadge({
    required IconData icon,
    required String text,
    required Color color,
    required Color bg,
    required Color border,
  }) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
      decoration: BoxDecoration(
        color: bg,
        borderRadius: BorderRadius.circular(8),
        border: Border.all(color: border, width: 1),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          Icon(icon, size: 14, color: color),
          const SizedBox(width: 6),
          Text(
            text,
            style: TextStyle(
              fontSize: 11,
              fontWeight: FontWeight.w600,
              color: color,
            ),
          ),
        ],
      ),
    );
  }
}
