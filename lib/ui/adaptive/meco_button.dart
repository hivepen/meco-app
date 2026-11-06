import 'package:flutter/foundation.dart';
import 'package:macos_ui/macos_ui.dart';
import 'package:material_ui/material_ui.dart';

enum MecoButtonStyle { filled, outlined }

class MecoButton extends StatelessWidget {
  final VoidCallback? onPressed;
  final Widget child;
  final MecoButtonStyle style;
  final ControlSize controlSize;

  const MecoButton({
    super.key,
    required this.onPressed,
    required this.child,
    this.style = MecoButtonStyle.filled,
    this.controlSize = ControlSize.regular,
  });

  @override
  Widget build(BuildContext context) {
    final isMac = defaultTargetPlatform == TargetPlatform.macOS;
    if (isMac) {
      return PushButton(
        controlSize: controlSize,
        secondary: style == MecoButtonStyle.outlined ? true : null,
        onPressed: onPressed,
        child: child,
      );
    }

    if (style == MecoButtonStyle.outlined) {
      return OutlinedButton(
        onPressed: onPressed,
        child: child,
      );
    }

    return FilledButton(
      onPressed: onPressed,
      child: child,
    );
  }
}
