import 'dart:async';
import 'package:flutter/foundation.dart';
import 'package:flutter/gestures.dart';
import 'package:liquid_glass_widgets/liquid_glass_widgets.dart';
import 'package:macos_ui/macos_ui.dart';
import 'package:material_ui/material_ui.dart';
import 'package:flutter/services.dart';
import 'package:url_launcher/url_launcher.dart';
import 'package:window_manager/window_manager.dart';
import 'desktop/desktop_tray_service.dart';
import 'models/nauta_account.dart';
import 'state/nauta_view_model.dart';
import 'ui/accounts_screen.dart';
import 'ui/adaptive/meco_nav_destination.dart';
import 'ui/add_edit_account_screen.dart';
import 'ui/app_icons.dart';
import 'ui/home_screen.dart';
import 'ui/nauta_theme.dart';
import 'ui/network_screen.dart';
import 'ui/settings_screen.dart';

const double kExpandedBreakpoint = 720.0;

void main() async {
  WidgetsFlutterBinding.ensureInitialized();
  if (isDesktop) {
    await windowManager.ensureInitialized();
    if (defaultTargetPlatform == TargetPlatform.macOS) {
      await WindowManipulator.initialize(enableWindowDelegate: true);
    }
    final windowOptions = WindowOptions(
      size: const Size(1100, 750),
      minimumSize: const Size(400, 600),
      center: true,
      backgroundColor: Colors.transparent,
      skipTaskbar: false,
      titleBarStyle: defaultTargetPlatform == TargetPlatform.macOS
          ? TitleBarStyle.hidden
          : TitleBarStyle.normal,
    );
    windowManager.waitUntilReadyToShow(windowOptions, () async {
      await windowManager.setMinimumSize(const Size(400, 600));
      await windowManager.show();
      await windowManager.focus();
    });
  }

  final viewModel = NautaViewModel();
  await viewModel.initialize();

  if (isDesktop) {
    await DesktopTrayService.instance.initialize(viewModel);
  }

  await LiquidGlassWidgets.initialize();

  runApp(
    LiquidGlassWidgets.wrap(
      brightnessResolver: Theme.maybeBrightnessOf,
      adaptiveQuality: true,
      child: MecoRootApp(viewModel: viewModel),
    ),
  );
}

class MecoScrollBehavior extends MaterialScrollBehavior {
  const MecoScrollBehavior();

  @override
  Set<PointerDeviceKind> get dragDevices => {
        PointerDeviceKind.touch,
        PointerDeviceKind.mouse,
        PointerDeviceKind.trackpad,
        PointerDeviceKind.stylus,
      };

  @override
  Widget buildScrollbar(
      BuildContext context, Widget child, ScrollableDetails details) {
    if (isDesktop) {
      return Scrollbar(
        controller: details.controller,
        thumbVisibility: true,
        child: child,
      );
    }
    return super.buildScrollbar(context, child, details);
  }
}

class MacosSystemAccentScope extends StatefulWidget {
  final Widget Function(
    BuildContext context,
    AccentColor macosAccent,
    bool isWindowMain,
  ) builder;

  const MacosSystemAccentScope({super.key, required this.builder});

  @override
  State<MacosSystemAccentScope> createState() => _MacosSystemAccentScopeState();
}

class _MacosSystemAccentScopeState extends State<MacosSystemAccentScope> {
  StreamSubscription<void>? _accentSub;
  StreamSubscription<bool>? _windowMainSub;

  @override
  void initState() {
    super.initState();
    if (!kIsWeb && defaultTargetPlatform == TargetPlatform.macOS) {
      _accentSub = AccentColorListener.instance.onChanged.listen((_) {
        if (mounted) setState(() {});
      });
      _windowMainSub = WindowMainStateListener.instance.onChanged.listen((_) {
        if (mounted) setState(() {});
      });
    }
  }

  @override
  void dispose() {
    _accentSub?.cancel();
    _windowMainSub?.cancel();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final isMac = !kIsWeb && defaultTargetPlatform == TargetPlatform.macOS;
    final macosAccent = isMac
        ? (AccentColorListener.instance.currentAccentColor ?? AccentColor.blue)
        : AccentColor.blue;
    final isWindowMain = isMac
        ? WindowMainStateListener.instance.isMainWindow
        : true;

    return widget.builder(context, macosAccent, isWindowMain);
  }
}

class MecoRootApp extends StatelessWidget {
  final NautaViewModel viewModel;

  const MecoRootApp({super.key, required this.viewModel});

  @override
  Widget build(BuildContext context) {
    return ListenableBuilder(
      listenable: viewModel,
      builder: (context, _) {
        final themeModeInt = viewModel.uiState.themeMode;
        final themeMode = switch (themeModeInt) {
          1 => ThemeMode.light,
          2 => ThemeMode.dark,
          _ => ThemeMode.system,
        };

        return MacosSystemAccentScope(
          builder: (context, macosAccent, isWindowMain) {
            final isMac = !kIsWeb && defaultTargetPlatform == TargetPlatform.macOS;

            final lightAccentColor = isMac
                ? MacosThemeData(
                    brightness: Brightness.light,
                    accentColor: macosAccent,
                    isMainWindow: isWindowMain,
                  ).primaryColor
                : null;

            final darkAccentColor = isMac
                ? MacosThemeData(
                    brightness: Brightness.dark,
                    accentColor: macosAccent,
                    isMainWindow: isWindowMain,
                  ).primaryColor
                : null;

            final lightThemeData = NautaTheme.lightTheme(
              macosAccentColor: lightAccentColor,
            );
            final darkThemeData = NautaTheme.darkTheme(
              macosAccentColor: darkAccentColor,
            );

            Widget app = MaterialApp(
              title: 'Meco',
              debugShowCheckedModeBanner: false,
              theme: lightThemeData,
              darkTheme: darkThemeData,
              themeMode: themeMode,
              scrollBehavior: const MecoScrollBehavior(),
              home: MecoApp(viewModel: viewModel),
            );

            if (isMac) {
              final platformBrightness =
                  MediaQuery.maybeOf(context)?.platformBrightness ??
                      Brightness.light;
              final effectiveBrightness = switch (themeMode) {
                ThemeMode.light => Brightness.light,
                ThemeMode.dark => Brightness.dark,
                ThemeMode.system => platformBrightness,
              };

              app = MacosTheme(
                data: MacosThemeData(
                  brightness: effectiveBrightness,
                  accentColor: macosAccent,
                  isMainWindow: isWindowMain,
                ),
                child: app,
              );
            }

            return app;
          },
        );
      },
    );
  }
}

enum _ScreenType {
  home,
  accounts,
  network,
  settings,
  accountForm,
}

class MecoApp extends StatefulWidget {
  final NautaViewModel viewModel;

  const MecoApp({super.key, required this.viewModel});

  @override
  State<MecoApp> createState() => _MecoAppState();
}

class _MecoAppState extends State<MecoApp> {
  _ScreenType _currentScreen = _ScreenType.home;
  NautaAccount? _accountToEdit;
  bool _initialEmptyCheckDone = false;
  String? _shownError;

  @override
  void initState() {
    super.initState();
    widget.viewModel.onNavigateHomeFromShortcut = () {
      if (mounted) {
        setState(() {
          _currentScreen = _ScreenType.home;
          _accountToEdit = null;
        });
      }
    };
    widget.viewModel.addListener(_onViewModelChanged);
  }

  @override
  void dispose() {
    widget.viewModel.removeListener(_onViewModelChanged);
    widget.viewModel.onNavigateHomeFromShortcut = null;
    super.dispose();
  }

  void _onViewModelChanged() {
    if (!mounted) return;

    final accountsNullable = widget.viewModel.accounts;
    if (!_initialEmptyCheckDone && accountsNullable != null) {
      _initialEmptyCheckDone = true;
      if (accountsNullable.isEmpty && _currentScreen == _ScreenType.home) {
        setState(() {
          _currentScreen = _ScreenType.accountForm;
          _accountToEdit = null;
        });
      }
    }

    final error = widget.viewModel.uiState.error;
    if (error != null && error != _shownError) {
      _shownError = error;
      WidgetsBinding.instance.addPostFrameCallback((_) {
        if (!mounted) return;
        showDialog(
          context: context,
          builder: (dialogContext) => AlertDialog(
            icon: Icon(AppIcons.warning),
            title: const Text('Error'),
            content: Text(error),
            actions: [
              TextButton(
                onPressed: () {
                  Navigator.of(dialogContext).pop();
                  widget.viewModel.clearError();
                },
                child: const Text('OK'),
              ),
            ],
          ),
        ).then((_) {
          _shownError = null;
          widget.viewModel.clearError();
        });
      });
    } else if (error == null) {
      _shownError = null;
    }
  }

  void _showInfoDialog() {
    showDialog(
      context: context,
      builder: (dialogContext) => AlertDialog(
        title: const Text('Acerca de Meco'),
        content: const Text(
          'Cliente Meco (Nauta) para Android.\nDesarrollado para facilitar la conectividad con el portal Nauta de ETECSA.\n\nDiseño minimalista inspirado en Smart Home.',
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.of(dialogContext).pop(),
            child: const Text('Cerrar'),
          ),
        ],
      ),
    );
  }

  void _showDeveloperAuthNotification(NautaAccount account) {
    if (widget.viewModel.uiState.isDeveloperModeEnabled) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text(
            'Debug Auth:\nUsuario: ${account.username}\nContraseña: ${account.passwordEncrypted}',
          ),
          duration: const Duration(seconds: 4),
        ),
      );
    }
  }

  int get _selectedNavIndex {
    final activeId = switch (_currentScreen) {
      _ScreenType.home => NavDestinationId.home,
      _ScreenType.accounts => NavDestinationId.accounts,
      _ScreenType.network => NavDestinationId.network,
      _ScreenType.settings => NavDestinationId.settings,
      _ScreenType.accountForm => NavDestinationId.accounts,
    };
    return MecoNavDestination.destinations.indexWhere((d) => d.id == activeId);
  }

  bool _isDestinationActive(NavDestinationId id) {
    switch (id) {
      case NavDestinationId.home:
        return _currentScreen == _ScreenType.home;
      case NavDestinationId.accounts:
        return _currentScreen == _ScreenType.accounts ||
            _currentScreen == _ScreenType.accountForm;
      case NavDestinationId.network:
        return _currentScreen == _ScreenType.network;
      case NavDestinationId.settings:
        return _currentScreen == _ScreenType.settings;
    }
  }

  void _onDestinationSelected(NavDestinationId id) {
    setState(() {
      _accountToEdit = null;
      switch (id) {
        case NavDestinationId.home:
          _currentScreen = _ScreenType.home;
          break;
        case NavDestinationId.accounts:
          _currentScreen = _ScreenType.accounts;
          break;
        case NavDestinationId.network:
          _currentScreen = _ScreenType.network;
          break;
        case NavDestinationId.settings:
          _currentScreen = _ScreenType.settings;
          break;
      }
    });
  }

  Map<ShortcutActivator, VoidCallback> get _shortcuts {
    final isMac = defaultTargetPlatform == TargetPlatform.macOS;
    return {
      SingleActivator(LogicalKeyboardKey.digit1, meta: isMac, control: !isMac): () {
        setState(() {
          _accountToEdit = null;
          _currentScreen = _ScreenType.home;
        });
      },
      SingleActivator(LogicalKeyboardKey.digit2, meta: isMac, control: !isMac): () {
        setState(() {
          _accountToEdit = null;
          _currentScreen = _ScreenType.accounts;
        });
      },
      SingleActivator(LogicalKeyboardKey.digit3, meta: isMac, control: !isMac): () {
        setState(() {
          _accountToEdit = null;
          _currentScreen = _ScreenType.network;
        });
      },
      SingleActivator(LogicalKeyboardKey.digit4, meta: isMac, control: !isMac): () {
        setState(() {
          _accountToEdit = null;
          _currentScreen = _ScreenType.settings;
        });
      },
      SingleActivator(LogicalKeyboardKey.keyR, meta: isMac, control: !isMac): () {
        widget.viewModel.refreshStatus();
      },
    };
  }

  Widget _buildDrawer(BuildContext context, ColorScheme colorScheme, ThemeData theme) {
    return NavigationDrawer(
      backgroundColor: colorScheme.surface,
      children: [
        const SizedBox(height: 32.0),
        Padding(
          padding: const EdgeInsets.symmetric(horizontal: 24.0, vertical: 16.0),
          child: Text(
            'Meco',
            style: theme.textTheme.headlineMedium?.copyWith(
              fontWeight: FontWeight.bold,
              color: colorScheme.primary,
            ),
          ),
        ),
        ...MecoNavDestination.destinations.map((dest) {
          final isSelected = _isDestinationActive(dest.id);
          return Padding(
            padding: const EdgeInsets.symmetric(horizontal: 16.0, vertical: 4.0),
            child: ListTile(
              selected: isSelected,
              selectedTileColor: colorScheme.primaryContainer,
              shape: RoundedRectangleBorder(
                borderRadius: BorderRadius.circular(28.0),
              ),
              leading: Icon(
                dest.iconToken,
                color: isSelected
                    ? colorScheme.onPrimaryContainer
                    : colorScheme.onSurfaceVariant,
              ),
              title: Text(
                dest.labelKey,
                style: TextStyle(
                  fontWeight: isSelected
                      ? FontWeight.bold
                      : FontWeight.normal,
                  color: isSelected
                      ? colorScheme.onPrimaryContainer
                      : colorScheme.onSurface,
                ),
              ),
              onTap: () {
                Navigator.of(context).pop();
                _onDestinationSelected(dest.id);
              },
            ),
          );
        }),
        Padding(
          padding: const EdgeInsets.symmetric(horizontal: 16.0, vertical: 4.0),
          child: ListTile(
            shape: RoundedRectangleBorder(
              borderRadius: BorderRadius.circular(28.0),
            ),
            leading: Icon(
              AppIcons.accountCircle,
              color: theme.colorScheme.onSurfaceVariant.withValues(alpha: 0.5),
            ),
            title: const Text('Portal Nauta'),
            onTap: () {
              Navigator.of(context).pop();
              launchUrl(
                Uri.parse('https://portal.nauta.cu'),
                mode: LaunchMode.inAppBrowserView,
              );
            },
          ),
        ),
        const Spacer(),
        Divider(color: theme.colorScheme.onSurfaceVariant.withAlpha(20)),
        Padding(
          padding: const EdgeInsets.symmetric(horizontal: 16.0, vertical: 4.0),
          child: ListTile(
            shape: RoundedRectangleBorder(
              borderRadius: BorderRadius.circular(28.0),
            ),
            leading: Icon(
              AppIcons.info,
              color: theme.colorScheme.onSurfaceVariant.withValues(alpha: 0.5),
            ),
            title: const Text('Acerca de Meco'),
            onTap: () {
              Navigator.of(context).pop();
              _showInfoDialog();
            },
          ),
        ),
        Padding(
          padding: const EdgeInsets.symmetric(horizontal: 16.0, vertical: 4.0),
          child: ListTile(
            shape: RoundedRectangleBorder(
              borderRadius: BorderRadius.circular(28.0),
            ),
            leading: Icon(AppIcons.favorite, color: Colors.red),
            title: const Text('Apoyar'),
            onTap: () {
              Navigator.of(context).pop();
              launchUrl(
                Uri.parse('https://hivepen.com'),
                mode: LaunchMode.externalApplication,
              );
            },
          ),
        ),
      ],
    );
  }

  Widget _buildSideRail(BuildContext context, ColorScheme colorScheme, ThemeData theme) {
    final isMac = defaultTargetPlatform == TargetPlatform.macOS;

    final headerWidget = DragToMoveArea(
      child: Container(
        width: double.infinity,
        padding: EdgeInsets.only(
          left: isMac ? 20.0 : 24.0,
          right: 20.0,
          top: isMac ? 38.0 : 32.0,
          bottom: 12.0,
        ),
        child: Text(
          'Meco',
          style: (isMac
                  ? theme.textTheme.titleLarge?.copyWith(fontSize: 20.0)
                  : theme.textTheme.headlineMedium)
              ?.copyWith(
            fontWeight: FontWeight.bold,
            color: isMac ? colorScheme.onSurface : colorScheme.primary,
          ),
        ),
      ),
    );

    if (isMac) {
      final macosTheme = MacosTheme.maybeOf(context);
      final isWindowMain = WindowMainStateListener.instance.isMainWindow;
      final activeAccentColor = macosTheme != null
          ? MacosThemeData(
              brightness: theme.brightness,
              accentColor: macosTheme.accentColor,
              isMainWindow: true,
            ).primaryColor
          : colorScheme.primary;

      final selectedFgColor =
          isWindowMain ? colorScheme.onPrimary : activeAccentColor;

      final railContent = Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          headerWidget,
          const SizedBox(height: 8.0),
          ...MecoNavDestination.destinations.map((dest) {
            final isSelected = _isDestinationActive(dest.id);
            return Padding(
              padding: const EdgeInsets.symmetric(horizontal: 10.0, vertical: 2.0),
              child: Material(
                color: Colors.transparent,
                borderRadius: BorderRadius.circular(8.0),
                clipBehavior: Clip.antiAlias,
                child: InkWell(
                  borderRadius: BorderRadius.circular(8.0),
                  onTap: () => _onDestinationSelected(dest.id),
                  child: Container(
                    padding: const EdgeInsets.symmetric(horizontal: 10.0, vertical: 7.0),
                    decoration: BoxDecoration(
                      color: isSelected ? colorScheme.primary : Colors.transparent,
                      borderRadius: BorderRadius.circular(8.0),
                    ),
                    child: Row(
                      children: [
                        Icon(
                          dest.iconToken,
                          size: 18.0,
                          color: isSelected
                              ? selectedFgColor
                              : colorScheme.onSurfaceVariant,
                        ),
                        const SizedBox(width: 10.0),
                        Text(
                          dest.labelKey,
                          style: TextStyle(
                            fontSize: 13.5,
                            fontWeight: isSelected
                                ? FontWeight.w600
                                : FontWeight.normal,
                            color: isSelected
                                ? selectedFgColor
                                : colorScheme.onSurface,
                          ),
                        ),
                      ],
                    ),
                  ),
                ),
              ),
            );
          }),
          const Spacer(),
          Divider(
            color: colorScheme.onSurfaceVariant.withAlpha(20),
            indent: 14,
            endIndent: 14,
          ),
          Padding(
            padding: const EdgeInsets.symmetric(horizontal: 10.0, vertical: 2.0),
            child: Material(
              color: Colors.transparent,
              borderRadius: BorderRadius.circular(8.0),
              clipBehavior: Clip.antiAlias,
              child: InkWell(
                borderRadius: BorderRadius.circular(8.0),
                onTap: () {
                  launchUrl(
                    Uri.parse('https://portal.nauta.cu'),
                    mode: LaunchMode.inAppBrowserView,
                  );
                },
                child: Container(
                  padding: const EdgeInsets.symmetric(horizontal: 10.0, vertical: 6.0),
                  child: Row(
                    children: [
                      Icon(
                        AppIcons.accountCircle,
                        size: 16.0,
                        color: colorScheme.onSurfaceVariant.withValues(alpha: 0.7),
                      ),
                      const SizedBox(width: 10.0),
                      Text(
                        'Portal Nauta',
                        style: TextStyle(
                          fontSize: 12.0,
                          color: colorScheme.onSurface,
                        ),
                      ),
                    ],
                  ),
                ),
              ),
            ),
          ),
          Padding(
            padding: const EdgeInsets.symmetric(horizontal: 10.0, vertical: 2.0),
            child: Material(
              color: Colors.transparent,
              borderRadius: BorderRadius.circular(8.0),
              clipBehavior: Clip.antiAlias,
              child: InkWell(
                borderRadius: BorderRadius.circular(8.0),
                onTap: _showInfoDialog,
                child: Container(
                  padding: const EdgeInsets.symmetric(horizontal: 10.0, vertical: 6.0),
                  child: Row(
                    children: [
                      Icon(
                        AppIcons.info,
                        size: 16.0,
                        color: colorScheme.onSurfaceVariant.withValues(alpha: 0.7),
                      ),
                      const SizedBox(width: 10.0),
                      Text(
                        'Acerca de Meco',
                        style: TextStyle(
                          fontSize: 12.0,
                          color: colorScheme.onSurface,
                        ),
                      ),
                    ],
                  ),
                ),
              ),
            ),
          ),
          Padding(
            padding: const EdgeInsets.symmetric(horizontal: 10.0, vertical: 2.0),
            child: Material(
              color: Colors.transparent,
              borderRadius: BorderRadius.circular(8.0),
              clipBehavior: Clip.antiAlias,
              child: InkWell(
                borderRadius: BorderRadius.circular(8.0),
                onTap: () {
                  launchUrl(
                    Uri.parse('https://hivepen.com'),
                    mode: LaunchMode.externalApplication,
                  );
                },
                child: Container(
                  padding: const EdgeInsets.symmetric(horizontal: 10.0, vertical: 6.0),
                  child: Row(
                    children: [
                      Icon(
                        AppIcons.favorite,
                        size: 16.0,
                        color: Colors.red,
                      ),
                      const SizedBox(width: 10.0),
                      Text(
                        'Apoyar',
                        style: TextStyle(
                          fontSize: 12.0,
                          color: colorScheme.onSurface,
                        ),
                      ),
                    ],
                  ),
                ),
              ),
            ),
          ),
          const SizedBox(height: 12.0),
        ],
      );

      if (!isWindowMain) {
        return Container(
          width: 224,
          height: double.infinity,
          margin: const EdgeInsets.only(
            left: 10.0,
            top: 10.0,
            bottom: 10.0,
            right: 6.0,
          ),
          clipBehavior: Clip.antiAlias,
          decoration: ShapeDecoration(
            color: colorScheme.surfaceContainer,
            shape: const LiquidRoundedSuperellipse(borderRadius: 16),
          ),
          child: railContent,
        );
      }

      return GlassContainer(
        width: 224,
        height: double.infinity,
        margin: const EdgeInsets.only(
          left: 10.0,
          top: 10.0,
          bottom: 10.0,
          right: 6.0,
        ),
        useOwnLayer: true,
        shape: const LiquidRoundedSuperellipse(borderRadius: 16),
        clipBehavior: Clip.antiAlias,
        padding: EdgeInsets.zero,
        child: DecoratedBox(
          decoration: BoxDecoration(
            gradient: LinearGradient(
              begin: Alignment.topCenter,
              end: Alignment.bottomCenter,
              colors: [
                colorScheme.primary.withValues(alpha: 0.08),
                colorScheme.primary.withValues(alpha: 0.0),
              ],
            ),
          ),
          child: railContent,
        ),
      );
    }

    return Material(
      color: colorScheme.surfaceContainer,
      child: SizedBox(
        width: 240,
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          headerWidget,
          const SizedBox(height: 16.0),
          ...MecoNavDestination.destinations.map((dest) {
            final isSelected = _isDestinationActive(dest.id);
            return Padding(
              padding: const EdgeInsets.symmetric(horizontal: 12.0, vertical: 4.0),
              child: ListTile(
                selected: isSelected,
                selectedTileColor: colorScheme.primaryContainer,
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(28.0),
                ),
                leading: Icon(
                  dest.iconToken,
                  color: isSelected
                      ? colorScheme.onPrimaryContainer
                      : colorScheme.onSurfaceVariant,
                ),
                title: Text(
                  dest.labelKey,
                  style: TextStyle(
                    fontWeight: isSelected
                        ? FontWeight.bold
                        : FontWeight.normal,
                    color: isSelected
                        ? colorScheme.onPrimaryContainer
                        : colorScheme.onSurface,
                  ),
                ),
                onTap: () => _onDestinationSelected(dest.id),
              ),
            );
          }),
          const Spacer(),
          Divider(color: colorScheme.onSurfaceVariant.withAlpha(20), indent: 16, endIndent: 16),
          Padding(
            padding: const EdgeInsets.symmetric(horizontal: 12.0, vertical: 4.0),
            child: ListTile(
              shape: RoundedRectangleBorder(
                borderRadius: BorderRadius.circular(28.0),
              ),
              leading: Icon(
                AppIcons.accountCircle,
                color: theme.colorScheme.onSurfaceVariant.withValues(alpha: 0.5),
              ),
              title: const Text('Portal Nauta'),
              onTap: () {
                launchUrl(
                  Uri.parse('https://portal.nauta.cu'),
                  mode: LaunchMode.inAppBrowserView,
                );
              },
            ),
          ),
          Padding(
            padding: const EdgeInsets.symmetric(horizontal: 12.0, vertical: 4.0),
            child: ListTile(
              shape: RoundedRectangleBorder(
                borderRadius: BorderRadius.circular(28.0),
              ),
              leading: Icon(
                AppIcons.info,
                color: theme.colorScheme.onSurfaceVariant.withValues(alpha: 0.5),
              ),
              title: const Text('Acerca de Meco'),
              onTap: _showInfoDialog,
            ),
          ),
          Padding(
            padding: const EdgeInsets.symmetric(horizontal: 12.0, vertical: 4.0),
            child: ListTile(
              shape: RoundedRectangleBorder(
                borderRadius: BorderRadius.circular(28.0),
              ),
              leading: Icon(AppIcons.favorite, color: Colors.red),
              title: const Text('Apoyar'),
              onTap: () {
                launchUrl(
                  Uri.parse('https://hivepen.com'),
                  mode: LaunchMode.externalApplication,
                );
              },
            ),
          ),
          const SizedBox(height: 16.0),
        ],
      ),
    ),
  );
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final colorScheme = theme.colorScheme;
    final uiState = widget.viewModel.uiState;
    final accounts = widget.viewModel.accounts ?? const <NautaAccount>[];
    final screenWidth = MediaQuery.of(context).size.width;
    final isExpanded = screenWidth >= kExpandedBreakpoint;

    Widget scaffoldContent;

    if (isExpanded) {
      scaffoldContent = Scaffold(
        // backgroundColor: colorScheme.surface,
        floatingActionButton:
            _currentScreen == _ScreenType.accounts &&
                    defaultTargetPlatform != TargetPlatform.macOS
                ? FloatingActionButton(
                    backgroundColor: colorScheme.primary,
                    elevation: 6.0,
                    onPressed: () {
                      setState(() {
                        _accountToEdit = null;
                        _currentScreen = _ScreenType.accountForm;
                      });
                    },
                    child: Icon(
                      AppIcons.add,
                      color: Colors.white,
                      semanticLabel: 'Añadir Cuenta',
                    ),
                  )
                : null,
        body: Row(
          children: [
            _buildSideRail(context, colorScheme, theme),
            if (defaultTargetPlatform != TargetPlatform.macOS)
              VerticalDivider(
                width: 1,
                thickness: 1,
                color: colorScheme.onSurfaceVariant.withAlpha(20),
              ),
            Expanded(
              child: Center(
                child: ConstrainedBox(
                  constraints: BoxConstraints(
                    maxWidth: _currentScreen == _ScreenType.settings
                        ? double.infinity
                        : 720.0,
                  ),
                  child: _buildBody(uiState, accounts),
                ),
              ),
            ),
          ],
        ),
      );
    } else {
      final isMac = defaultTargetPlatform == TargetPlatform.macOS;
      scaffoldContent = Scaffold(
        backgroundColor: colorScheme.surface,
        appBar: PreferredSize(
          preferredSize: Size.fromHeight(
            isMac ? (kToolbarHeight + 28.0) : kToolbarHeight,
          ),
          child: Padding(
            padding: EdgeInsets.only(top: isMac ? 28.0 : 0.0),
            child: AppBar(
              backgroundColor: Colors.transparent,
              elevation: 0,
              scrolledUnderElevation: 0,
              title: Text(
                'Meco',
                style: TextStyle(
                  fontWeight: FontWeight.bold,
                  color: colorScheme.onSurface,
                ),
              ),
              leading: Builder(
                builder: (drawerContext) => IconButton(
                  icon: Icon(
                    AppIcons.menu,
                    semanticLabel: 'Menú Principal',
                  ),
                  onPressed: () => Scaffold.of(drawerContext).openDrawer(),
                ),
              ),
            ),
          ),
        ),
        drawer: _buildDrawer(context, colorScheme, theme),
        bottomNavigationBar: _currentScreen == _ScreenType.accountForm
            ? null
            : NavigationBar(
                backgroundColor: colorScheme.surface,
                selectedIndex: _selectedNavIndex,
                onDestinationSelected: (index) {
                  final destination = MecoNavDestination.destinations[index];
                  _onDestinationSelected(destination.id);
                },
                destinations: MecoNavDestination.destinations.map((dest) {
                  return NavigationDestination(
                    icon: Icon(dest.iconToken, semanticLabel: dest.labelKey),
                    label: dest.labelKey,
                  );
                }).toList(),
              ),
        floatingActionButton:
            _currentScreen == _ScreenType.accounts &&
                    defaultTargetPlatform != TargetPlatform.macOS
                ? FloatingActionButton(
                    backgroundColor: colorScheme.primary,
                    elevation: 6.0,
                    onPressed: () {
                      setState(() {
                        _accountToEdit = null;
                        _currentScreen = _ScreenType.accountForm;
                      });
                    },
                    child: Icon(
                      AppIcons.add,
                      color: Colors.white,
                      semanticLabel: 'Añadir Cuenta',
                    ),
                  )
                : null,
        body: _buildBody(uiState, accounts),
      );
    }

    Widget appWidget = CallbackShortcuts(
      bindings: _shortcuts,
      child: Focus(
        autofocus: true,
        child: scaffoldContent,
      ),
    );

    if (defaultTargetPlatform == TargetPlatform.macOS) {
      return PlatformMenuBar(
        menus: [
          PlatformMenu(
            label: 'Meco',
            menus: [
              if (PlatformProvidedMenuItem.hasMenu(
                  PlatformProvidedMenuItemType.about))
                const PlatformProvidedMenuItem(
                  type: PlatformProvidedMenuItemType.about,
                ),
              PlatformMenuItemGroup(
                members: [
                  if (PlatformProvidedMenuItem.hasMenu(
                      PlatformProvidedMenuItemType.quit))
                    const PlatformProvidedMenuItem(
                      type: PlatformProvidedMenuItemType.quit,
                    ),
                ],
              ),
            ],
          ),
          PlatformMenu(
            label: 'Navegación',
            menus: [
              PlatformMenuItem(
                label: 'Inicio',
                shortcut: const SingleActivator(
                    LogicalKeyboardKey.digit1, meta: true),
                onSelected: () {
                  setState(() {
                    _accountToEdit = null;
                    _currentScreen = _ScreenType.home;
                  });
                },
              ),
              PlatformMenuItem(
                label: 'Cuentas',
                shortcut: const SingleActivator(
                    LogicalKeyboardKey.digit2, meta: true),
                onSelected: () {
                  setState(() {
                    _accountToEdit = null;
                    _currentScreen = _ScreenType.accounts;
                  });
                },
              ),
              PlatformMenuItem(
                label: 'Red',
                shortcut: const SingleActivator(
                    LogicalKeyboardKey.digit3, meta: true),
                onSelected: () {
                  setState(() {
                    _accountToEdit = null;
                    _currentScreen = _ScreenType.network;
                  });
                },
              ),
              PlatformMenuItem(
                label: 'Ajustes',
                shortcut: const SingleActivator(
                    LogicalKeyboardKey.digit4, meta: true),
                onSelected: () {
                  setState(() {
                    _accountToEdit = null;
                    _currentScreen = _ScreenType.settings;
                  });
                },
              ),
            ],
          ),
          PlatformMenu(
            label: 'Red',
            menus: [
              PlatformMenuItem(
                label: 'Refrescar estado',
                shortcut: const SingleActivator(
                    LogicalKeyboardKey.keyR, meta: true),
                onSelected: () {
                  widget.viewModel.refreshStatus();
                },
              ),
            ],
          ),
        ],
        child: appWidget,
      );
    }

    return appWidget;
  }

  Widget _buildBody(UiState uiState, List<NautaAccount> accounts) {
    switch (_currentScreen) {
      case _ScreenType.accountForm:
        return AddEditAccountScreen(
          accountToEdit: _accountToEdit,
          canCancel: accounts.isNotEmpty,
          onCancel: () {
            setState(() {
              _accountToEdit = null;
              _currentScreen = _ScreenType.accounts;
            });
          },
          onSave: (id, user, domain, pass, iconName, color) {
            final cleanUser = user.trim().split('@').first;
            final wasEmpty = accounts.isEmpty;
            widget.viewModel.saveAccount(
              id: id,
              username: cleanUser,
              domain: domain,
              pass: pass,
              iconName: iconName,
              avatarColor: color,
            );
            setState(() {
              _accountToEdit = null;
              _currentScreen =
                  wasEmpty ? _ScreenType.home : _ScreenType.accounts;
            });
          },
        );
      case _ScreenType.home:
        return HomeScreen(
          uiState: uiState,
          accounts: accounts,
          onConnect: (account) {
            _showDeveloperAuthNotification(account);
            widget.viewModel.connect(account);
          },
          onDisconnect: () => widget.viewModel.disconnect(),
          onScheduleDisconnect: (time) =>
              widget.viewModel.scheduleDisconnect(time),
          onCancelSchedule: () => widget.viewModel.cancelScheduledDisconnect(),
        );
      case _ScreenType.accounts:
        return AccountsScreen(
          uiState: uiState,
          accounts: accounts,
          onConnect: (account) {
            _showDeveloperAuthNotification(account);
            widget.viewModel.connect(account);
            setState(() {
              _currentScreen = _ScreenType.home;
            });
          },
          onDisconnect: () => widget.viewModel.disconnect(),
          onDeleteAccount: (account) => widget.viewModel.deleteAccount(account),
          onEditAccount: (account) {
            setState(() {
              _accountToEdit = account;
              _currentScreen = _ScreenType.accountForm;
            });
          },
          onClearError: () => widget.viewModel.clearError(),
          onAddAccount: () {
            setState(() {
              _accountToEdit = null;
              _currentScreen = _ScreenType.accountForm;
            });
          },
        );
      case _ScreenType.network:
        return NetworkScreen(
          uiState: uiState,
          onRefresh: () => widget.viewModel.refreshStatus(),
          onTestSpeed: () => widget.viewModel.runSpeedTest(),
        );
      case _ScreenType.settings:
        return SettingsScreen(
          uiState: uiState,
          onDeveloperModeChanged: (enabled) =>
              widget.viewModel.setDeveloperMode(enabled),
          onThemeModeChanged: (mode) => widget.viewModel.setThemeMode(mode),
          onRatesChanged: (intl, natl) =>
              widget.viewModel.setRates(intl, natl),
        );
    }
  }
}
