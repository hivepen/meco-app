import 'package:flutter/material.dart';
import 'package:url_launcher/url_launcher.dart';
import 'models/nauta_account.dart';
import 'state/nauta_view_model.dart';
import 'ui/accounts_screen.dart';
import 'ui/add_edit_account_screen.dart';
import 'ui/app_icons.dart';
import 'ui/home_screen.dart';
import 'ui/nauta_theme.dart';
import 'ui/network_screen.dart';
import 'ui/settings_screen.dart';

void main() {
  WidgetsFlutterBinding.ensureInitialized();
  final viewModel = NautaViewModel();
  viewModel.initialize();
  runApp(MecoRootApp(viewModel: viewModel));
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

        return MaterialApp(
          title: 'Meco',
          debugShowCheckedModeBanner: false,
          theme: NautaTheme.lightTheme,
          darkTheme: NautaTheme.darkTheme,
          themeMode: themeMode,
          home: MecoApp(viewModel: viewModel),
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
    switch (_currentScreen) {
      case _ScreenType.home:
        return 0;
      case _ScreenType.accounts:
        return 1;
      case _ScreenType.network:
        return 2;
      case _ScreenType.settings:
        return 3;
      case _ScreenType.accountForm:
        return 0;
    }
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final colorScheme = theme.colorScheme;
    final uiState = widget.viewModel.uiState;
    final accounts = widget.viewModel.accounts ?? const <NautaAccount>[];

    return Scaffold(
      backgroundColor: colorScheme.surface,
      appBar: AppBar(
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
      drawer: NavigationDrawer(
        backgroundColor: colorScheme.surface,
        children: [
          const SizedBox(height: 32.0),
          Padding(
            padding:
                const EdgeInsets.symmetric(horizontal: 24.0, vertical: 16.0),
            child: Text(
              'Meco',
              style: theme.textTheme.headlineMedium?.copyWith(
                fontWeight: FontWeight.bold,
                color: colorScheme.primary,
              ),
            ),
          ),
          Padding(
            padding: const EdgeInsets.symmetric(horizontal: 16.0, vertical: 4.0),
            child: ListTile(
              shape: RoundedRectangleBorder(
                borderRadius: BorderRadius.circular(28.0),
              ),
              leading: Icon(AppIcons.accountCircle, color: theme.colorScheme.onSurfaceVariant.withValues(alpha:0.5)),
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
          Spacer(),
          Divider(color: theme.colorScheme.onSurfaceVariant.withAlpha(20),),
          Padding(
            padding: const EdgeInsets.symmetric(horizontal: 16.0, vertical: 4.0),
            child: ListTile(
              shape: RoundedRectangleBorder(
                borderRadius: BorderRadius.circular(28.0),
              ),
              leading: Icon(AppIcons.info, color: theme.colorScheme.onSurfaceVariant.withValues(alpha:0.5)),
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
      ),
      bottomNavigationBar: _currentScreen == _ScreenType.accountForm
          ? null
          : NavigationBar(
              backgroundColor: colorScheme.surface,
              selectedIndex: _selectedNavIndex,
              onDestinationSelected: (index) {
                setState(() {
                  _accountToEdit = null;
                  switch (index) {
                    case 0:
                      _currentScreen = _ScreenType.home;
                      break;
                    case 1:
                      _currentScreen = _ScreenType.accounts;
                      break;
                    case 2:
                      _currentScreen = _ScreenType.network;
                      break;
                    case 3:
                      _currentScreen = _ScreenType.settings;
                      break;
                  }
                });
              },
              destinations: [
                NavigationDestination(
                  icon: Icon(AppIcons.home, semanticLabel: 'Inicio'),
                  label: 'Inicio',
                ),
                NavigationDestination(
                  icon: Icon(AppIcons.accounts, semanticLabel: 'Cuentas'),
                  label: 'Cuentas',
                ),
                NavigationDestination(
                  icon: Icon(AppIcons.network, semanticLabel: 'Red'),
                  label: 'Red',
                ),
                NavigationDestination(
                  icon: Icon(AppIcons.settings, semanticLabel: 'Ajustes'),
                  label: 'Ajustes',
                ),
              ],
            ),
      floatingActionButton: _currentScreen == _ScreenType.accounts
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
