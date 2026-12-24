import 'package:flutter/widgets.dart';
import 'package:weider/core/theme/app_layout.dart';

/// Centers [child] with a constrained [maxWidth] on medium and expanded
/// window size classes, while rendering full width on compact screens.
///
/// Uses [LayoutBuilder] constraints so split-screen resizing is handled
/// accurately.
class ResponsiveCenter extends StatelessWidget {
  const ResponsiveCenter({
    super.key,
    required this.child,
    this.maxWidth = AppLayout.contentMaxWidth,
    this.padding,
  });

  final Widget child;
  final double maxWidth;
  final EdgeInsetsGeometry? padding;

  @override
  Widget build(BuildContext context) {
    final content = padding != null
        ? Padding(padding: padding!, child: child)
        : child;

    return LayoutBuilder(
      builder: (context, constraints) {
        if (constraints.maxWidth < AppLayout.mediumBreakpoint) {
          return content;
        }
        return Center(
          child: ConstrainedBox(
            constraints: BoxConstraints(maxWidth: maxWidth),
            child: content,
          ),
        );
      },
    );
  }
}
