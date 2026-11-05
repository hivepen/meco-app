import 'package:cupertino_ui/cupertino_ui.dart';
import 'package:flutter/foundation.dart';
import 'package:material_ui/material_ui.dart';

/// Sistema de íconos semántico para Meco.
///
/// Proporciona tokens semánticos para la navegación y acciones genéricas de UI.
/// Mapea los íconos según la plataforma actual ([defaultTargetPlatform]):
/// - iOS / macOS -> CupertinoIcons
/// - Android / Windows / Linux -> Icons (Material)
/// Si una plataforma no define un mapeo específico para un token, se usa
/// el ícono de Material como fallback obligatorio.
abstract final class AppIcons {
  static IconData get home => _getIcon(
        material: Icons.home,
        cupertino: CupertinoIcons.home,
      );

  static IconData get accounts => _getIcon(
        material: Icons.people,
        cupertino: CupertinoIcons.person_2,
      );

  static IconData get network => _getIcon(
        material: Icons.speed,
        cupertino: CupertinoIcons.speedometer,
      );

  static IconData get settings => _getIcon(
        material: Icons.settings,
        cupertino: CupertinoIcons.gear_alt,
      );

  static IconData get menu => _getIcon(
        material: Icons.menu,
        cupertino: CupertinoIcons.bars,
      );

  static IconData get add => _getIcon(
        material: Icons.add,
        cupertino: CupertinoIcons.add,
      );

  static IconData get edit => _getIcon(
        material: Icons.edit,
        cupertino: CupertinoIcons.pencil,
      );

  static IconData get delete => _getIcon(
        material: Icons.delete,
        cupertino: CupertinoIcons.trash,
      );

  static IconData get check => _getIcon(
        material: Icons.check,
        cupertino: CupertinoIcons.check_mark,
      );

  static IconData get refresh => _getIcon(
        material: Icons.refresh,
        cupertino: CupertinoIcons.refresh,
      );

  static IconData get warning => _getIcon(
        material: Icons.warning,
        cupertino: CupertinoIcons.exclamationmark_triangle,
      );

  static IconData get info => _getIcon(
        material: Icons.info,
        cupertino: CupertinoIcons.info,
      );

  static IconData get favorite => _getIcon(
        material: Icons.favorite,
        cupertino: CupertinoIcons.heart_fill,
      );

  static IconData get accountCircle => _getIcon(
        material: Icons.account_circle,
        cupertino: CupertinoIcons.person_circle,
      );

  static IconData get timer => _getIcon(
        material: Icons.timer,
        cupertino: CupertinoIcons.timer,
      );

  static IconData get timerOff => _getIcon(
        material: Icons.timer_off,
        cupertino: CupertinoIcons.stopwatch_fill,
      );

  static IconData get attachMoney => _getIcon(
        material: Icons.attach_money,
        cupertino: CupertinoIcons.money_dollar,
      );

  static IconData get wifi => _getIcon(
        material: Icons.wifi,
        cupertino: CupertinoIcons.wifi,
      );

  static IconData get cellTower => _getIcon(
        material: Icons.cell_tower,
        cupertino: CupertinoIcons.antenna_radiowaves_left_right,
      );

  static IconData get router => _getIcon(
        material: Icons.settings_ethernet,
        cupertino: CupertinoIcons.slider_horizontal_3,
      );

  static IconData _getIcon({
    required IconData material,
    IconData? cupertino,
    TargetPlatform? platformOverride,
  }) {
    final platform = platformOverride ?? defaultTargetPlatform;
    switch (platform) {
      case TargetPlatform.iOS:
      case TargetPlatform.macOS:
        return cupertino ?? material;
      case TargetPlatform.android:
      case TargetPlatform.fuchsia:
      case TargetPlatform.linux:
      case TargetPlatform.windows:
        return material;
    }
  }
}
