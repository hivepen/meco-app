import 'dart:io';
import 'package:flutter_local_notifications/flutter_local_notifications.dart';
import 'package:tray_manager/tray_manager.dart';
import 'package:window_manager/window_manager.dart';
import '../models/nauta_account.dart';
import '../state/nauta_view_model.dart';

class DesktopTrayService with WindowListener {
  static final DesktopTrayService instance = DesktopTrayService._internal();
  DesktopTrayService._internal();

  final FlutterLocalNotificationsPlugin _notificationsPlugin =
      FlutterLocalNotificationsPlugin();

  NautaViewModel? _viewModel;
  TrayIcon? _trayIcon;
  Menu? _menu;
  bool _initialized = false;

  Future<void> initialize(NautaViewModel viewModel) async {
    if (!isDesktop || _initialized) return;
    _initialized = true;
    _viewModel = viewModel;

    windowManager.addListener(this);
    await windowManager.setPreventClose(true);

    await _initNotifications();
    await _initTray();

    _viewModel?.onConnectionDropped = _handleConnectionDropped;
    _viewModel?.onAutoReconnectSucceeded = _handleAutoReconnectSucceeded;
    _viewModel?.onAutoReconnectFailed = _handleAutoReconnectFailed;

    _viewModel?.addListener(_updateTrayMenu);
    await _updateTrayMenu();
  }

  Future<void> _initNotifications() async {
    const darwinSettings = DarwinInitializationSettings(
      requestAlertPermission: true,
      requestBadgePermission: true,
      requestSoundPermission: true,
    );
    const linuxSettings = LinuxInitializationSettings(
      defaultActionName: 'Abrir Meco',
    );
    const initSettings = InitializationSettings(
      macOS: darwinSettings,
      linux: linuxSettings,
    );
    await _notificationsPlugin.initialize(
      settings: initSettings,
      onDidReceiveNotificationResponse: (response) async {
        await showWindow();
      },
    );
  }

  Future<void> _initTray() async {
    _trayIcon = TrayIcon.createWithIdentifier('meco_tray') ?? TrayIcon.create();
    if (_trayIcon == null) return;

    final String iconPath = Platform.isWindows
        ? 'assets/app_icon.ico'
        : 'assets/app_icon.png';

    try {
      _trayIcon!.icon = ImageAsset.fromAsset(iconPath);
    } catch (_) {
      // Fallback
    }

    _trayIcon!.setTooltip('Meco - Nauta Hogar');

    _trayIcon!.addListener((event) {
      if (event is TrayIconClickedEvent || event is TrayIconDoubleClickedEvent) {
        showWindow();
      }
    });
  }

  Future<void> showNotification({
    required String title,
    required String body,
  }) async {
    if (!isDesktop) return;
    try {
      const darwinDetails = DarwinNotificationDetails(
        presentAlert: true,
        presentBadge: true,
        presentSound: true,
      );
      const linuxDetails = LinuxNotificationDetails();
      const details = NotificationDetails(
        macOS: darwinDetails,
        linux: linuxDetails,
      );
      await _notificationsPlugin.show(
        id: 101,
        title: title,
        body: body,
        notificationDetails: details,
      );
    } catch (_) {
      // Ignore notification errors
    }
  }

  Future<void> _updateTrayMenu() async {
    final vm = _viewModel;
    if (vm == null || !isDesktop || _trayIcon == null) return;

    final uiState = vm.uiState;
    final isOnline = uiState.isOnline;
    final isAutoReconnecting = uiState.isAutoReconnecting;
    final isLoading = uiState.isLoading;
    final accounts = vm.accounts ?? <NautaAccount>[];

    String statusText;
    if (isAutoReconnecting) {
      statusText =
          'Meco: Reconectando... (${uiState.autoReconnectAttempt}/5)';
    } else if (isLoading) {
      statusText = 'Meco: Conectando...';
    } else if (isOnline) {
      statusText = 'Meco: Conectado (${uiState.activeUsername})';
    } else {
      statusText = 'Meco: Desconectado';
    }

    final menu = Menu.create();
    if (menu == null) return;

    final statusItem = MenuItem.createWithLabelAndType(
      statusText,
      MenuItemType.normal,
    );
    if (statusItem != null) {
      statusItem.isEnabled = false;
      menu.addItem(statusItem);
    }

    menu.addSeparator();

    final connectItem = MenuItem.createWithLabelAndType(
      'Conectar',
      MenuItemType.normal,
    );
    if (connectItem != null) {
      connectItem.isEnabled = !isOnline && !isLoading && accounts.isNotEmpty;
      connectItem.addListener((event) {
        if (event is MenuItemClickedEvent) {
          final account = vm.lastConnectedAccount ??
              (vm.accounts != null && vm.accounts!.isNotEmpty
                  ? vm.accounts!.first
                  : null);
          if (account != null) {
            vm.connect(account);
          } else {
            showWindow();
          }
        }
      });
      menu.addItem(connectItem);
    }

    final disconnectItem = MenuItem.createWithLabelAndType(
      'Desconectar',
      MenuItemType.normal,
    );
    if (disconnectItem != null) {
      disconnectItem.isEnabled = isOnline || isLoading;
      disconnectItem.addListener((event) {
        if (event is MenuItemClickedEvent) {
          vm.disconnect();
        }
      });
      menu.addItem(disconnectItem);
    }

    menu.addSeparator();

    final openItem = MenuItem.createWithLabelAndType(
      'Abrir ventana',
      MenuItemType.normal,
    );
    if (openItem != null) {
      openItem.addListener((event) {
        if (event is MenuItemClickedEvent) {
          showWindow();
        }
      });
      menu.addItem(openItem);
    }

    menu.addSeparator();

    final quitItem = MenuItem.createWithLabelAndType(
      'Salir',
      MenuItemType.normal,
    );
    if (quitItem != null) {
      quitItem.addListener((event) async {
        if (event is MenuItemClickedEvent) {
          await windowManager.setPreventClose(false);
          await windowManager.destroy();
        }
      });
      menu.addItem(quitItem);
    }

    _menu?.dispose();
    _menu = menu;
    _trayIcon!.setContextMenu(menu);
    _trayIcon!.setTooltip(statusText);
  }

  void _handleConnectionDropped() {
    showNotification(
      title: 'Conexión interrumpida',
      body:
          'Se ha perdido la sesión con Nauta Hogar. Intentando reconectar...',
    );
  }

  void _handleAutoReconnectSucceeded() {
    showNotification(
      title: 'Conexión reestablecida',
      body: 'Se ha reconectado exitosamente a Nauta Hogar.',
    );
  }

  void _handleAutoReconnectFailed() {
    showNotification(
      title: 'Auto-reconexión fallida',
      body: 'No se pudo reestablecer la conexión tras varios intentos.',
    );
  }

  Future<void> showWindow() async {
    await windowManager.show();
    await windowManager.focus();
  }

  @override
  void onWindowClose() async {
    if (isDesktop) {
      final isPrevent = await windowManager.isPreventClose();
      if (isPrevent) {
        await windowManager.hide();
      }
    }
  }

  void dispose() {
    if (!isDesktop) return;
    _viewModel?.removeListener(_updateTrayMenu);
    windowManager.removeListener(this);
    _menu?.dispose();
    _trayIcon?.dispose();
  }
}
