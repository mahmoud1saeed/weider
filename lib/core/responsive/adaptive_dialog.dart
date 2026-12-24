import 'package:flutter/material.dart';
import 'package:weider/core/theme/app_layout.dart';

/// Shows a modal bottom sheet on compact windows (`< 600`) and a centered
/// [AlertDialog] constrained to [maxWidth] (default `540`) on medium and
/// expanded windows (`>= 600`).
Future<T?> showAdaptiveDialog<T>({
  required BuildContext context,
  required WidgetBuilder builder,
  Widget? title,
  List<Widget>? actions,
  double maxWidth = AppLayout.dialogMaxWidth,
  bool isDismissible = true,
  bool enableDrag = true,
  bool isScrollControlled = true,
  bool useSafeArea = true,
  bool useRootNavigator = true,
  ShapeBorder? shape,
  Color? backgroundColor,
  EdgeInsetsGeometry? contentPadding,
}) {
  if (AppLayout.isCompact(context)) {
    return showModalBottomSheet<T>(
      context: context,
      isDismissible: isDismissible,
      enableDrag: enableDrag,
      isScrollControlled: isScrollControlled,
      useSafeArea: useSafeArea,
      useRootNavigator: useRootNavigator,
      shape: shape,
      backgroundColor: backgroundColor,
      builder: (sheetContext) {
        final content = builder(sheetContext);
        if (title == null && (actions == null || actions.isEmpty)) {
          return content;
        }
        return Padding(
          padding: contentPadding ?? EdgeInsets.zero,
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              if (title != null) title,
              Flexible(child: content),
              if (actions != null && actions.isNotEmpty)
                OverflowBar(
                  alignment: MainAxisAlignment.end,
                  spacing: 8,
                  children: actions,
                ),
            ],
          ),
        );
      },
    );
  }

  return showDialog<T>(
    context: context,
    barrierDismissible: isDismissible,
    useSafeArea: useSafeArea,
    useRootNavigator: useRootNavigator,
    builder: (dialogContext) => Center(
      child: ConstrainedBox(
        constraints: BoxConstraints(maxWidth: maxWidth),
        child: AlertDialog(
          backgroundColor: backgroundColor,
          shape: shape,
          title: title,
          contentPadding: contentPadding,
          content: builder(dialogContext),
          actions: actions,
        ),
      ),
    ),
  );
}
