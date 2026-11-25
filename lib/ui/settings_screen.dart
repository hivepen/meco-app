import 'package:flutter/foundation.dart';
import 'package:macos_ui/macos_ui.dart';
import 'package:material_ui/material_ui.dart';
import 'package:settings_ui/settings_ui.dart';
// ignore: implementation_imports
import 'package:settings_ui/src/split/macos_split.dart';
// ignore: implementation_imports
import 'package:settings_ui/src/split/split_scopes.dart';
import '../state/nauta_view_model.dart';
import 'adaptive/meco_dialog.dart';
import 'app_icons.dart';
import 'settings/settings_registry.dart';

class SettingsScreen extends StatelessWidget {
  final UiState uiState;
  final void Function(bool enabled) onDeveloperModeChanged;
  final void Function(int mode) onThemeModeChanged;
  final void Function(double international, double national) onRatesChanged;

  const SettingsScreen({
    super.key,
    required this.uiState,
    required this.onDeveloperModeChanged,
    required this.onThemeModeChanged,
    required this.onRatesChanged,
  });

  void _showThemeDialog(BuildContext context) {
    const options = ['Sistema', 'Claro', 'Oscuro'];
    showMecoDialog(
      context: context,
      title: const Text('Seleccionar Tema'),
      icon: Icon(AppIcons.settings, size: 48),
      content: Builder(
        builder: (dialogContext) {
          return RadioGroup<int>(
            groupValue: uiState.themeMode,
            onChanged: (val) {
              if (val != null) {
                onThemeModeChanged(val);
                if (dialogContext.mounted) {
                  Navigator.of(dialogContext).pop();
                }
              }
            },
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: List.generate(options.length, (index) {
                return ListTile(
                  title: Text(options[index]),
                  leading: Radio<int>(
                    value: index,
                  ),
                  onTap: () {
                    onThemeModeChanged(index);
                    if (dialogContext.mounted) {
                      Navigator.of(dialogContext).pop();
                    }
                  },
                );
              }),
            ),
          );
        },
      ),
      actions: [
        TextButton(
          onPressed: null,
          child: const Text('Cancelar'),
        ),
      ],
    );
  }

  void _showRatesDialog(BuildContext context) {
    final intController =
        TextEditingController(text: uiState.rateInternational.toString());
    final natController =
        TextEditingController(text: uiState.rateNational.toString());

    showMecoDialog(
      context: context,
      title: const Text('Configurar Tarifas'),
      icon: Icon(AppIcons.edit, size: 48),
      content: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          TextField(
            controller: intController,
            keyboardType:
                const TextInputType.numberWithOptions(decimal: true),
            decoration: const InputDecoration(
              labelText: 'Internacional (CUP/h)',
              border: OutlineInputBorder(),
            ),
          ),
          const SizedBox(height: 8.0),
          TextField(
            controller: natController,
            keyboardType:
                const TextInputType.numberWithOptions(decimal: true),
            decoration: const InputDecoration(
              labelText: 'Nacional (CUP/h)',
              border: OutlineInputBorder(),
            ),
          ),
        ],
      ),
      actions: [
        TextButton(
          onPressed: null,
          child: const Text('Cancelar'),
        ),
        TextButton(
          onPressed: () {
            final intl = double.tryParse(intController.text.trim()) ??
                uiState.rateInternational;
            final natl = double.tryParse(natController.text.trim()) ??
                uiState.rateNational;
            onRatesChanged(intl, natl);
          },
          child: const Text('Guardar'),
        ),
      ],
    );
  }

  @override
  Widget build(BuildContext context) {
    final width = MediaQuery.sizeOf(context).width;
    final isExpanded = width >= 720.0;
    final theme = Theme.of(context);
    final colorScheme = theme.colorScheme;
    final isMac = defaultTargetPlatform == TargetPlatform.macOS;

    final settingsTheme = isMac
        ? SettingsThemeData(
            selectedTileColor: colorScheme.primary,
            leadingIconsColor: colorScheme.primary,
          )
        : null;

    if (isExpanded) {
      return SettingsSplitView(
        title: const Text('Ajustes'),
        layout: SettingsSplitLayout.split,
        initialDestinationId: SettingsRegistry.themeMode.sectionId,
        lightTheme: settingsTheme,
        darkTheme: settingsTheme,
        sections: [
          SettingsSection(
            title: const Text('Apariencia'),
            tiles: [
              SettingsTile.navigation(
                leading: _SidebarLeadingIcon(
                  iconToken: SettingsRegistry.themeMode.iconToken,
                  sectionId: SettingsRegistry.themeMode.sectionId,
                ),
                title: Text(SettingsRegistry.themeMode.titleKey),
                value: Text(
                  SettingsRegistry.themeMode.valueFormatter!(uiState.themeMode),
                ),
                destination: SettingsDestination(
                  id: SettingsRegistry.themeMode.sectionId,
                  title: const Text('Apariencia'),
                  builder: (context) => SettingsList(
                    lightTheme: settingsTheme,
                    darkTheme: settingsTheme,
                    sections: [
                      SettingsSection(
                        title: const Text('Tema de la aplicación'),
                        tiles: [
                          SettingsTile(
                            title: const Text('Sistema'),
                            trailing: uiState.themeMode == 0
                                ? Icon(AppIcons.check)
                                : null,
                            onPressed: (_) => onThemeModeChanged(0),
                          ),
                          SettingsTile(
                            title: const Text('Claro'),
                            trailing: uiState.themeMode == 1
                                ? Icon(AppIcons.check)
                                : null,
                            onPressed: (_) => onThemeModeChanged(1),
                          ),
                          SettingsTile(
                            title: const Text('Oscuro'),
                            trailing: uiState.themeMode == 2
                                ? Icon(AppIcons.check)
                                : null,
                            onPressed: (_) => onThemeModeChanged(2),
                          ),
                        ],
                      ),
                    ],
                  ),
                ),
              ),
            ],
          ),
          SettingsSection(
            title: const Text('Tarifas (CUP / Hora)'),
            tiles: [
              SettingsTile.navigation(
                leading: _SidebarLeadingIcon(
                  iconToken: SettingsRegistry.rateInternational.iconToken,
                  sectionId: SettingsRegistry.rateInternational.sectionId,
                ),
                title: const Text('Tarifas'),
                value: Text(
                  '${uiState.rateInternational} / ${uiState.rateNational} CUP',
                ),
                destination: SettingsDestination(
                  id: SettingsRegistry.rateInternational.sectionId,
                  title: const Text('Tarifas (CUP / Hora)'),
                  builder: (context) => SettingsList(
                    lightTheme: settingsTheme,
                    darkTheme: settingsTheme,
                    sections: [
                      SettingsSection(
                        title: const Text('Tarifas Configuradas'),
                        tiles: [
                          SettingsTile(
                            title: Text(
                              SettingsRegistry.rateInternational.titleKey,
                            ),
                            value: Text(
                              SettingsRegistry.rateInternational
                                  .valueFormatter!(uiState.rateInternational),
                            ),
                            onPressed: (_) => _showRatesDialog(context),
                          ),
                          SettingsTile(
                            title: Text(
                              SettingsRegistry.rateNational.titleKey,
                            ),
                            value: Text(
                              SettingsRegistry.rateNational
                                  .valueFormatter!(uiState.rateNational),
                            ),
                            onPressed: (_) => _showRatesDialog(context),
                          ),
                          SettingsTile(
                            leading: Icon(AppIcons.edit),
                            title: const Text('Editar Tarifas'),
                            onPressed: (_) => _showRatesDialog(context),
                          ),
                        ],
                      ),
                    ],
                  ),
                ),
              ),
            ],
          ),
          SettingsSection(
            title: const Text('Avanzado'),
            tiles: [
              SettingsTile.navigation(
                leading: _SidebarLeadingIcon(
                  iconToken: SettingsRegistry.devMode.iconToken,
                  sectionId: SettingsRegistry.devMode.sectionId,
                ),
                title: Text(SettingsRegistry.devMode.titleKey),
                value: Text(
                  uiState.isDeveloperModeEnabled ? 'Activado' : 'Desactivado',
                ),
                destination: SettingsDestination(
                  id: SettingsRegistry.devMode.sectionId,
                  title: const Text('Avanzado'),
                  builder: (context) => SettingsList(
                    lightTheme: settingsTheme,
                    darkTheme: settingsTheme,
                    sections: [
                      SettingsSection(
                        title: const Text('Opciones Desarrollador'),
                        tiles: [
                          SettingsTile.switchTile(
                            leading: Icon(SettingsRegistry.devMode.iconToken),
                            title: Text(SettingsRegistry.devMode.titleKey),
                            description: Text(
                              SettingsRegistry.devMode.subtitleKey!,
                            ),
                            initialValue: uiState.isDeveloperModeEnabled,
                            onToggle: onDeveloperModeChanged,
                            activeSwitchColor: isMac ? colorScheme.primary : null,
                          ),
                        ],
                      ),
                    ],
                  ),
                ),
              ),
            ],
          ),
        ],
      );
    }

    return SettingsList(
      lightTheme: settingsTheme,
      darkTheme: settingsTheme,
      sections: [
        SettingsSection(
          title: const Text('Apariencia'),
          tiles: [
            SettingsTile(
              leading: Icon(SettingsRegistry.themeMode.iconToken),
              title: Text(SettingsRegistry.themeMode.titleKey),
              value: Text(
                SettingsRegistry.themeMode.valueFormatter!(uiState.themeMode),
              ),
              onPressed: (context) => _showThemeDialog(context),
            ),
          ],
        ),
        SettingsSection(
          title: const Text('Tarifas (CUP / Hora)'),
          tiles: [
            SettingsTile(
              leading: Icon(SettingsRegistry.rateInternational.iconToken),
              title: const Text('Tarifas'),
              value: Text(
                '${uiState.rateInternational} / ${uiState.rateNational} CUP',
              ),
              description: Text(
                'Internacional: ${uiState.rateInternational} CUP | Nacional: ${uiState.rateNational} CUP',
              ),
              onPressed: (context) => _showRatesDialog(context),
            ),
          ],
        ),
        SettingsSection(
          title: const Text('Avanzado'),
          tiles: [
            SettingsTile.switchTile(
              leading: Icon(SettingsRegistry.devMode.iconToken),
              title: Text(SettingsRegistry.devMode.titleKey),
              description: Text(SettingsRegistry.devMode.subtitleKey!),
              initialValue: uiState.isDeveloperModeEnabled,
              onToggle: onDeveloperModeChanged,
              activeSwitchColor: isMac ? colorScheme.primary : null,
            ),
          ],
        ),
      ],
    );
  }
}

class _SidebarLeadingIcon extends StatelessWidget {
  final IconData iconToken;
  final String sectionId;

  const _SidebarLeadingIcon({
    required this.iconToken,
    required this.sectionId,
  });

  @override
  Widget build(BuildContext context) {
    final isMac = defaultTargetPlatform == TargetPlatform.macOS;
    if (!isMac) {
      return Icon(iconToken);
    }

    final theme = Theme.of(context);
    final colorScheme = theme.colorScheme;
    final scope = SettingsSplitListScope.maybeOf(context);
    final isSelected =
        scope != null && scope.isSplit && scope.selectedId == sectionId;

    if (!isSelected) {
      return Icon(iconToken, color: colorScheme.primary);
    }

    final isWindowActive = MacosWindowActivity.isActiveOf(context);
    if (isWindowActive) {
      return Icon(iconToken);
    }

    final macosTheme = MacosTheme.maybeOf(context);
    final activeAccentColor = macosTheme != null
        ? MacosThemeData(
            brightness: theme.brightness,
            accentColor: macosTheme.accentColor,
            isMainWindow: true,
          ).primaryColor
        : colorScheme.primary;

    return Icon(iconToken, color: activeAccentColor);
  }
}
