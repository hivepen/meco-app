import 'package:flutter/foundation.dart';
import 'package:macos_ui/macos_ui.dart';
import 'package:material_ui/material_ui.dart';

Future<T?> showMecoSheet<T>({
  required BuildContext context,
  required WidgetBuilder builder,
  bool barrierDismissible = true,
  bool isScrollControlled = false,
}) {
  final isMac = defaultTargetPlatform == TargetPlatform.macOS;
  if (isMac) {
    return showMacosSheet<T>(
      context: context,
      barrierDismissible: barrierDismissible,
      builder: (context) => MacosSheet(
        child: builder(context),
      ),
    );
  }

  return showModalBottomSheet<T>(
    context: context,
    isDismissible: barrierDismissible,
    isScrollControlled: isScrollControlled,
    builder: builder,
  );
}
