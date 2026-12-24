import 'package:flutter/material.dart';

/// Shared spacing, corner radii, and responsive breakpoint tokens.
abstract final class AppLayout {
  AppLayout._();

  // Spacing scale
  static const double xs = 4.0;
  static const double sm = 8.0;
  static const double md = 12.0;
  static const double lg = 16.0;
  static const double xl = 24.0;
  static const double xxl = 32.0;

  // Radii
  static const double radiusSm = 8.0;
  static const double radiusMd = 12.0;
  static const double radiusLg = 16.0;
  static const double radiusPill = 24.0;

  // Responsive breakpoints & constraints (Material 3 Window Size Classes)
  static const double mediumBreakpoint = 600.0;
  static const double expandedBreakpoint = 600.0;
  static const double expandedWidthBreakpoint = 840.0;
  static const double maxContentWidth = 600.0;
  static const double contentMaxWidth = 720.0;
  static const double dialogMaxWidth = 540.0;

  static bool isWidthExpanded(double width) => width >= expandedBreakpoint;

  static bool isMedium(double width) =>
      width >= mediumBreakpoint && width < expandedWidthBreakpoint;

  static bool isExpandedWidth(double width) => width >= expandedWidthBreakpoint;

  static double maxContentWidthFor(double width) =>
      width >= mediumBreakpoint ? contentMaxWidth : maxContentWidth;

  static double maxContentWidthOf(BuildContext context) =>
      maxContentWidthFor(MediaQuery.sizeOf(context).width);

  static bool isCompact(BuildContext context) =>
      MediaQuery.sizeOf(context).width < expandedBreakpoint;

  static bool isExpanded(BuildContext context) =>
      MediaQuery.sizeOf(context).width >= expandedBreakpoint;
}

extension ResponsiveContext on BuildContext {
  bool get isCompact => AppLayout.isCompact(this);
  bool get isExpanded => AppLayout.isExpanded(this);
  bool get isMedium => AppLayout.isMedium(MediaQuery.sizeOf(this).width);
  bool get isExpandedWidth =>
      AppLayout.isExpandedWidth(MediaQuery.sizeOf(this).width);
}
