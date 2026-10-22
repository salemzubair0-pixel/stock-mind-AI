import 'package:flutter/material.dart';

import '../../../core/theme/app_theme.dart';

class BackendConnectionStatus extends StatelessWidget {
  final bool isOnline;
  final bool isChecked;
  final bool isChecking;
  final String message;
  final VoidCallback onRefresh;

  const BackendConnectionStatus({
    super.key,
    required this.isOnline,
    required this.isChecked,
    required this.isChecking,
    required this.message,
    required this.onRefresh,
  });

  @override
  Widget build(BuildContext context) {
    final color = isOnline ? AppTheme.accent : const Color(0xFFB45309);
    final label = isChecking
        ? 'جارٍ فحص اتصال الخادم…'
        : (isOnline ? 'خادم التحليل متصل' : 'تعذر تأكيد اتصال الخادم');

    return Container(
      width: double.infinity,
      padding: const EdgeInsetsDirectional.fromSTEB(12, 9, 8, 9),
      decoration: BoxDecoration(
        color: isOnline ? const Color(0xFFF0FDF4) : const Color(0xFFFFFBEB),
        border: Border.all(color: color.withValues(alpha: 0.24)),
        borderRadius: BorderRadius.circular(12),
      ),
      child: Row(
        children: [
          if (isChecking)
            SizedBox(
              width: 18,
              height: 18,
              child: CircularProgressIndicator(
                strokeWidth: 2,
                color: color,
              ),
            )
          else
            Icon(
              isOnline ? Icons.cloud_done_outlined : Icons.cloud_off_outlined,
              color: color,
              size: 19,
            ),
          const SizedBox(width: 9),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              mainAxisSize: MainAxisSize.min,
              children: [
                Text(
                  label,
                  style: TextStyle(
                    color: color,
                    fontWeight: FontWeight.w700,
                    fontSize: 12,
                  ),
                ),
                if (isChecked && !isOnline && message.trim().isNotEmpty) ...[
                  const SizedBox(height: 2),
                  const Text(
                    'قد يتعذر الرفع أو التحليل حتى يعود الخادم للاتصال.',
                    style: TextStyle(
                      color: AppTheme.textSecondary,
                      fontSize: 11,
                      height: 1.3,
                    ),
                  ),
                ],
              ],
            ),
          ),
          IconButton(
            tooltip: 'إعادة فحص اتصال الخادم',
            onPressed: isChecking ? null : onRefresh,
            icon: const Icon(Icons.refresh_rounded, size: 20),
            visualDensity: VisualDensity.compact,
            color: AppTheme.textSecondary,
          ),
        ],
      ),
    );
  }
}
