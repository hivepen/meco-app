import 'package:flutter/widgets.dart';

enum SettingTileType {
  switchToggle,
  singleChoice,
  dialogNumeric,
  action,
}

class SettingSpec<T> {
  final String id;
  final String sectionId;
  final String titleKey;
  final String? subtitleKey;
  final SettingTileType tileType;
  final String persistenceKey;
  final T defaultValue;
  final IconData iconToken;
  final List<T>? options;
  final String Function(T value)? valueFormatter;

  const SettingSpec({
    required this.id,
    required this.sectionId,
    required this.titleKey,
    this.subtitleKey,
    required this.tileType,
    required this.persistenceKey,
    required this.defaultValue,
    required this.iconToken,
    this.options,
    this.valueFormatter,
  });
}
