import 'package:flutter/material.dart';

/// Layout manager tailored specifically for Web & Desktop environments.
/// Ensures the application consistently delivers the comprehensive Web & Desktop interface.
class ResponsiveLayout extends StatelessWidget {
  final Widget? mobile;
  final Widget web;
  final Widget? tablet;

  const ResponsiveLayout({
    super.key,
    this.mobile,
    required this.web,
    this.tablet,
  });

  static const double mobileBreakpoint = 950.0;
  static const double tabletBreakpoint = 1200.0;

  /// The application targets Web & Desktop exclusively.
  static bool isMobile(BuildContext context) => false;

  static bool isTablet(BuildContext context) {
    final width = MediaQuery.sizeOf(context).width;
    return width < tabletBreakpoint;
  }

  static bool isWeb(BuildContext context) => true;

  @override
  Widget build(BuildContext context) {
    return LayoutBuilder(
      builder: (context, constraints) {
        if (constraints.maxWidth < tabletBreakpoint && tablet != null) {
          return tablet!;
        }
        return web;
      },
    );
  }
}
