import 'package:flutter/foundation.dart';
import 'package:macos_ui/macos_ui.dart';
import 'package:material_ui/material_ui.dart';
import '../app_icons.dart';
import 'meco_button.dart';

Future<T?> showMecoDialog<T>({
  required BuildContext context,
  required Widget title,
  required Widget content,
  List<Widget>? actions,
  Widget? icon,
  bool barrierDismissible = true,
}) {
  final isMac = defaultTargetPlatform == TargetPlatform.macOS;

  return showDialog<T>(
    context: context,
    barrierDismissible: barrierDismissible,
    builder: (dialogContext) {
      if (isMac) {
        PushButton primaryBtn = PushButton(
          controlSize: ControlSize.large,
          onPressed: () => Navigator.of(dialogContext).pop(),
          child: const Text('OK'),
        );
        PushButton? secondaryBtn;

        if (actions != null && actions.isNotEmpty) {
          if (actions.length == 1) {
            primaryBtn = _toPushButton(actions[0], dialogContext, controlSize: ControlSize.large);
          } else {
            primaryBtn = _toPushButton(actions.last, dialogContext, controlSize: ControlSize.large);
            secondaryBtn = _toPushButton(actions.first, dialogContext, controlSize: ControlSize.large, isSecondary: true);
          }
        }

        final isDark = Theme.of(dialogContext).brightness == Brightness.dark;
        final macosTheme = isDark ? MacosThemeData.dark() : MacosThemeData.light();

        return MacosTheme(
          data: macosTheme,
          child: Material(
            type: MaterialType.transparency,
            child: MacosAlertDialog(
              appIcon: icon ?? Icon(AppIcons.info, size: 48),
              title: title,
              message: content,
              primaryButton: primaryBtn,
              secondaryButton: secondaryBtn,
            ),
          ),
        );
      }

      final wrappedActions = actions?.map((action) => _wrapActionWidget(action, dialogContext)).toList();

      return AlertDialog(
        icon: icon,
        title: title,
        content: content,
        actions: wrappedActions,
      );
    },
  );
}

Widget _wrapActionWidget(Widget widget, BuildContext dialogContext) {
  VoidCallback? originalOnPressed;
  Widget child = const SizedBox.shrink();

  if (widget is TextButton) {
    originalOnPressed = widget.onPressed;
    child = widget.child ?? const SizedBox.shrink();
  } else if (widget is MecoButton) {
    originalOnPressed = widget.onPressed;
    child = widget.child;
  } else if (widget is PushButton) {
    originalOnPressed = widget.onPressed;
    child = widget.child;
  } else if (widget is ElevatedButton) {
    originalOnPressed = widget.onPressed;
    child = widget.child ?? const SizedBox.shrink();
  } else if (widget is OutlinedButton) {
    originalOnPressed = widget.onPressed;
    child = widget.child ?? const SizedBox.shrink();
  }

  void handleTap() {
    originalOnPressed?.call();
    if (dialogContext.mounted) {
      Navigator.of(dialogContext).pop();
    }
  }

  if (widget is TextButton) {
    return TextButton(
      onPressed: handleTap,
      child: child,
    );
  } else if (widget is MecoButton) {
    return MecoButton(
      onPressed: handleTap,
      style: widget.style,
      controlSize: widget.controlSize,
      child: child,
    );
  }

  return TextButton(
    onPressed: handleTap,
    child: child,
  );
}

PushButton _toPushButton(
  Widget widget,
  BuildContext dialogContext, {
  ControlSize controlSize = ControlSize.large,
  bool isSecondary = false,
}) {
  VoidCallback? originalOnPressed;
  Widget child = const SizedBox.shrink();
  bool isOutlined = isSecondary;

  if (widget is PushButton) {
    originalOnPressed = widget.onPressed;
    child = widget.child;
  } else if (widget is MecoButton) {
    originalOnPressed = widget.onPressed;
    child = widget.child;
    isOutlined = widget.style == MecoButtonStyle.outlined || isSecondary;
  } else if (widget is TextButton) {
    originalOnPressed = widget.onPressed;
    child = widget.child ?? const SizedBox.shrink();
  }

  void handleTap() {
    originalOnPressed?.call();
    if (dialogContext.mounted) {
      Navigator.of(dialogContext).pop();
    }
  }

  return PushButton(
    controlSize: controlSize,
    secondary: isOutlined ? true : null,
    onPressed: handleTap,
    child: child,
  );
}
