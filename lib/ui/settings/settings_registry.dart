import '../app_icons.dart';
import 'setting_spec.dart';

abstract final class SettingsRegistry {
  static const String sectionAppearance = 'appearance';
  static const String sectionTariffs = 'tariffs';
  static const String sectionAdvanced = 'advanced';

  static final themeMode = SettingSpec<int>(
    id: 'appearance_theme_mode',
    sectionId: sectionAppearance,
    titleKey: 'Tema',
    tileType: SettingTileType.singleChoice,
    persistenceKey: 'theme_mode',
    defaultValue: 0,
    iconToken: AppIcons.settings,
    options: const [0, 1, 2],
    valueFormatter: (val) {
      switch (val) {
        case 1:
          return 'Claro';
        case 2:
          return 'Oscuro';
        default:
          return 'Sistema';
      }
    },
  );

  static final rateInternational = SettingSpec<double>(
    id: 'rates_international',
    sectionId: sectionTariffs,
    titleKey: 'Tarifa Internacional',
    subtitleKey: 'CUP / Hora',
    tileType: SettingTileType.dialogNumeric,
    persistenceKey: 'rate_international',
    defaultValue: 12.5,
    iconToken: AppIcons.edit,
    valueFormatter: (val) => '$val CUP',
  );

  static final rateNational = SettingSpec<double>(
    id: 'rates_national',
    sectionId: sectionTariffs,
    titleKey: 'Tarifa Nacional',
    subtitleKey: 'CUP / Hora',
    tileType: SettingTileType.dialogNumeric,
    persistenceKey: 'rate_national',
    defaultValue: 2.5,
    iconToken: AppIcons.edit,
    valueFormatter: (val) => '$val CUP',
  );

  static final devMode = SettingSpec<bool>(
    id: 'advanced_dev_mode',
    sectionId: sectionAdvanced,
    titleKey: 'Modo Desarrollador',
    subtitleKey: 'Muestra información sensible al conectar.',
    tileType: SettingTileType.switchToggle,
    persistenceKey: 'dev_mode',
    defaultValue: false,
    iconToken: AppIcons.info,
  );

  static List<SettingSpec<dynamic>> get allSettings => [
        themeMode,
        rateInternational,
        rateNational,
        devMode,
      ];
}
