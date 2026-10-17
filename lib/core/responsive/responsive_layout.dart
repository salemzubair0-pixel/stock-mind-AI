import 'package:flutter/material.dart';

/// Helper widget to switch cleanly between mobile and web/desktop layouts
class ResponsiveLayout extends StatelessWidget {
  final Widget mobile;
  final Widget web;
  final Widget? tablet;

  const ResponsiveLayout({
    super.key,
    required this.mobile,
    required this.web,
    this.tablet,
  });

  static const double mobileBreakpoint = 950.0;
  static const double tabletBreakpoint = 1200.0;

  static bool isMobile(BuildContext context) =>
      MediaQuery.sizeOf(context).width < mobileBreakpoint;

  static bool isTablet(BuildContext context) {
    final width = MediaQuery.sizeOf(context).width;
    return width >= mobileBreakpoint && width < tabletBreakpoint;
  }

  static bool isWeb(BuildContext context) =>
      MediaQuery.sizeOf(context).width >= mobileBreakpoint;

  @override
  Widget build(BuildContext context) {
    return LayoutBuilder(
      builder: (context, constraints) {
        if (constraints.maxWidth >= tabletBreakpoint) {
          return web;
        } else if (constraints.maxWidth >= mobileBreakpoint) {
          return tablet ?? web;
        } else {
          return mobile;
        }
      },
    );
  }
}
