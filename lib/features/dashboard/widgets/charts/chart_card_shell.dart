import 'package:flutter/material.dart';

/// Shares chart-card interactions with every chart widget inside a chart grid.
/// The same chart can then be opened in a detail view without adding callback
/// parameters to all 18 existing chart-card constructors.
class ChartCardInteractionScope extends InheritedWidget {
  final VoidCallback? onTap;
  final bool isExpanded;

  const ChartCardInteractionScope({
    super.key,
    required super.child,
    this.onTap,
    this.isExpanded = false,
  });

  static ChartCardInteractionScope? maybeOf(BuildContext context) =>
      context.dependOnInheritedWidgetOfExactType<ChartCardInteractionScope>();

  static bool isExpandedOf(BuildContext context) =>
      maybeOf(context)?.isExpanded ?? false;

  @override
  bool updateShouldNotify(ChartCardInteractionScope oldWidget) =>
      onTap != oldWidget.onTap || isExpanded != oldWidget.isExpanded;
}

/// Clean, responsive, interactive container shell for dashboard chart cards.
/// Provides smooth hover lift, glowing emerald border, animated shadow,
/// consistent typography, badges, action slot, and responsive padding.
class ChartCardShell extends StatefulWidget {
  final String numBadge;
  final String title;
  final String? subtitle;
  final Widget? actionWidget;
  final Widget child;
  final bool isDesktop;
  final VoidCallback? onTap;

  const ChartCardShell({
    super.key,
    required this.numBadge,
    required this.title,
    this.subtitle,
    this.actionWidget,
    required this.child,
    this.isDesktop = false,
    this.onTap,
  });

  @override
  State<ChartCardShell> createState() => _ChartCardShellState();
}

class _ChartCardShellState extends State<ChartCardShell> {
  bool _isHovered = false;

  @override
  Widget build(BuildContext context) {
    final inheritedTap = ChartCardInteractionScope.maybeOf(context)?.onTap;
    final effectiveOnTap = widget.onTap ?? inheritedTap;

    return MouseRegion(
      cursor: effectiveOnTap != null
          ? SystemMouseCursors.click
          : SystemMouseCursors.basic,
      onEnter: (_) => setState(() => _isHovered = true),
      onExit: (_) => setState(() => _isHovered = false),
      child: GestureDetector(
        onTap: effectiveOnTap,
        child: AnimatedContainer(
          duration: const Duration(milliseconds: 220),
          curve: Curves.easeOutCubic,
          transform: Matrix4.translationValues(
            0,
            _isHovered ? -4 : 0,
            0,
          ),
          padding: EdgeInsets.all(widget.isDesktop ? 16 : 14),
          decoration: BoxDecoration(
            color: Colors.white,
            borderRadius: BorderRadius.circular(14),
            border: Border.all(
              color: _isHovered
                  ? const Color(0xFF005B41).withValues(alpha: 0.45)
                  : const Color(0xFFE2E8F0),
              width: _isHovered ? 1.5 : 1.0,
            ),
            boxShadow: [
              BoxShadow(
                color: _isHovered
                    ? const Color(0xFF005B41).withValues(alpha: 0.09)
                    : Colors.black.withValues(alpha: 0.02),
                blurRadius: _isHovered ? 16 : 6,
                offset: _isHovered ? const Offset(0, 6) : const Offset(0, 2),
              ),
              if (_isHovered)
                BoxShadow(
                  color: Colors.black.withValues(alpha: 0.03),
                  blurRadius: 4,
                  offset: const Offset(0, 2),
                ),
            ],
          ),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            mainAxisSize: MainAxisSize.min,
            children: [
              // Header Row
              Row(
                children: [
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        // Badge Number/Type with dynamic hover accent
                        AnimatedContainer(
                          duration: const Duration(milliseconds: 200),
                          padding: const EdgeInsets.symmetric(
                            horizontal: 7,
                            vertical: 2,
                          ),
                          decoration: BoxDecoration(
                            color: _isHovered
                                ? const Color(0xFFECFDF5)
                                : const Color(0xFFF1F5F9),
                            borderRadius: BorderRadius.circular(4),
                            border: Border.all(
                              color: _isHovered
                                  ? const Color(0xFFA7F3D0)
                                  : const Color(0xFFE2E8F0),
                            ),
                          ),
                          child: Text(
                            widget.numBadge,
                            maxLines: 1,
                            overflow: TextOverflow.ellipsis,
                            style: TextStyle(
                              fontSize: 9,
                              fontWeight: FontWeight.bold,
                              color: _isHovered
                                  ? const Color(0xFF005B41)
                                  : const Color(0xFF475569),
                            ),
                          ),
                        ),
                        const SizedBox(height: 5),

                        // Main Title with dynamic hover color
                        AnimatedDefaultTextStyle(
                          duration: const Duration(milliseconds: 200),
                          style: TextStyle(
                            fontFamily: Theme.of(context)
                                    .textTheme
                                    .bodyMedium
                                    ?.fontFamily ??
                                'Arial',
                            fontSize: widget.isDesktop ? 13 : 12,
                            fontWeight: FontWeight.w800,
                            color: _isHovered
                                ? const Color(0xFF005B41)
                                : const Color(0xFF0F172A),
                          ),
                          child: Text(
                            widget.title,
                            maxLines: 1,
                            overflow: TextOverflow.ellipsis,
                          ),
                        ),

                        // Optional Subtitle
                        if (widget.subtitle != null &&
                            widget.subtitle!.isNotEmpty) ...[
                          const SizedBox(height: 2),
                          Text(
                            widget.subtitle!,
                            maxLines: 1,
                            overflow: TextOverflow.ellipsis,
                            style: const TextStyle(
                              fontSize: 10,
                              color: Color(0xFF64748B),
                            ),
                          ),
                        ],
                      ],
                    ),
                  ),

                  if (effectiveOnTap != null) ...[
                    IconButton(
                      tooltip: 'فتح الرسم بالحجم الكامل',
                      onPressed: effectiveOnTap,
                      visualDensity: VisualDensity.compact,
                      constraints: const BoxConstraints.tightFor(width: 30, height: 30),
                      padding: EdgeInsets.zero,
                      icon: const Icon(
                        Icons.open_in_full_rounded,
                        size: 15,
                        color: Color(0xFF64748B),
                      ),
                    ),
                  ],

                  if (widget.actionWidget != null) ...[
                    const SizedBox(width: 8),
                    Flexible(
                      child: ClipRect(
                        child: FittedBox(
                          fit: BoxFit.scaleDown,
                          alignment: Alignment.centerLeft,
                          child: widget.actionWidget!,
                        ),
                      ),
                    ),
                  ],
                ],
              ),

              const SizedBox(height: 12),

              // Main Chart Canvas / Content
              widget.child,
            ],
          ),
        ),
      ),
    );
  }
}
