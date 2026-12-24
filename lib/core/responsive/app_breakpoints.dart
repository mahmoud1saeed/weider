import 'package:flutter/widgets.dart';

/// Material 3 Window Size Classes.
enum WindowSizeClass { compact, medium, expanded }

/// Material 3 breakpoint constants and helpers for responsive layouts.
abstract final class AppBreakpoints {
  /// Lower bound (inclusive) for the medium window size class (`600..839`).
  static const double medium = 600;

  /// Lower bound (inclusive) for the expanded window size class (`>= 840`).
  static const double expanded = 840;

  /// Default maximum width for centered body content on medium/expanded screens.
  static const double contentMaxWidth = 720;

  /// Default maximum width for adaptive dialogs on medium/expanded screens.
  static const double dialogMaxWidth = 540;

  /// Returns the [WindowSizeClass] for the given logical [width].
  static WindowSizeClass fromWidth(double width) {
    if (width >= expanded) return WindowSizeClass.expanded;
    if (width >= medium) return WindowSizeClass.medium;
    return WindowSizeClass.compact;
  }

  /// Returns the [WindowSizeClass] using [MediaQuery.sizeOf].
  static WindowSizeClass of(BuildContext context) {
    return fromWidth(MediaQuery.sizeOf(context).width);
  }

  /// Returns the [WindowSizeClass] from [LayoutBuilder] [constraints]
  /// so split-screen and multi-window widths are respected.
  static WindowSizeClass fromConstraints(BoxConstraints constraints) {
    return fromWidth(constraints.maxWidth);
  }

  static bool isCompactWidth(double width) => width < medium;

  static bool isMediumWidth(double width) =>
      width >= medium && width < expanded;

  static bool isExpandedWidth(double width) => width >= expanded;

  static bool isCompact(BuildContext context) =>
      of(context) == WindowSizeClass.compact;

  static bool isMedium(BuildContext context) =>
      of(context) == WindowSizeClass.medium;

  static bool isExpanded(BuildContext context) =>
      of(context) == WindowSizeClass.expanded;

  static bool isCompactConstraints(BoxConstraints constraints) =>
      fromConstraints(constraints) == WindowSizeClass.compact;

  static bool isMediumConstraints(BoxConstraints constraints) =>
      fromConstraints(constraints) == WindowSizeClass.medium;

  static bool isExpandedConstraints(BoxConstraints constraints) =>
      fromConstraints(constraints) == WindowSizeClass.expanded;

  static bool isTabletOrLarger(BuildContext context) =>
      MediaQuery.sizeOf(context).width >= medium;

  static bool isTabletConstraints(BoxConstraints constraints) =>
      constraints.maxWidth >= medium;
}
