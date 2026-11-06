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
  if (isMac) {
    PushButton primaryBtn = PushButton(
      controlSize: ControlSize.regular,
      onPressed: () => Navigator.of(context).pop(),
      child: const Text('OK'),
    );
    PushButton? secondaryBtn;

    if (actions != null && actions.isNotEmpty) {
      if (actions.length == 1) {
        primaryBtn = _toPushButton(actions[0]);
      } else {
        primaryBtn = _toPushButton(actions.last);
        secondaryBtn = _toPushButton(actions.first, isSecondary: true);
      }
    }

    return showMacosAlertDialog<T>(
      context: context,
      barrierDismissible: barrierDismissible,
      builder: (context) => MacosAlertDialog(
        appIcon: icon ?? Icon(AppIcons.info, size: 48),
        title: title,
        message: content,
        primaryButton: primaryBtn,
        secondaryButton: secondaryBtn,
      ),
    );
  }

  return showDialog<T>(
    context: context,
    barrierDismissible: barrierDismissible,
    builder: (context) => AlertDialog(
      icon: icon,
      title: title,
      content: content,
      actions: actions,
    ),
  );
}

PushButton _toPushButton(Widget widget, {bool isSecondary = false}) {
  if (widget is PushButton) {
    return widget;
  }
  if (widget is MecoButton) {
    return PushButton(
      controlSize: widget.controlSize,
      secondary: (widget.style == MecoButtonStyle.outlined || isSecondary) ? true : null,
      onPressed: widget.onPressed,
      child: widget.child,
    );
  }
  if (widget is TextButton) {
    return PushButton(
      controlSize: ControlSize.regular,
      secondary: isSecondary ? true : null,
      onPressed: widget.onPressed,
      child: widget.child ?? const SizedBox.shrink(),
    );
  }
  return PushButton(
    controlSize: ControlSize.regular,
    secondary: isSecondary ? true : null,
    onPressed: null,
    child: widget,
  );
}
