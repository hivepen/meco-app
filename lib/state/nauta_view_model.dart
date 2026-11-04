import 'dart:async';
import 'dart:math';
import 'package:flutter/foundation.dart';
import 'package:flutter/services.dart';
import '../data/account_repository.dart';
import '../data/app_database.dart';
import '../data/nauta_client.dart';
import '../data/network_monitor.dart';
import '../data/session_manager.dart';
import '../models/connection_status.dart';
import '../models/nauta_account.dart';

bool get isDesktop =>
    !kIsWeb &&
    (defaultTargetPlatform == TargetPlatform.macOS ||
        defaultTargetPlatform == TargetPlatform.windows ||
        defaultTargetPlatform == TargetPlatform.linux);

String formatTime(int secs) {
  final h = secs ~/ 3600;
  final m = (secs % 3600) ~/ 60;
  final s = secs % 60;
  final hStr = h.toString().padLeft(2, '0');
  final mStr = m.toString().padLeft(2, '0');
  final sStr = s.toString().padLeft(2, '0');
  return '$hStr:$mStr:$sStr';
}

class UiState {
  final bool isOnline;
  final ConnectionStatus connectionStatus;
  final bool isLoading;
  final int? connectingAccountId;
  final String remainingTime;
  final String activeUsername;
  final String? error;
  final int? wifiSignal;
  final int? cellSignal;
  final bool isTestingSpeed;
  final double? speedMbps;
  final bool isDeveloperModeEnabled;
  final int sessionDurationSecs;
  final int remainingSecs;
  final double currentCost;
  final double remainingProgress;
  final int themeMode;
  final double rateInternational;
  final double rateNational;
  final int scheduledDisconnectTime;
  final String? gatewayIp;
  final bool isAutoReconnecting;
  final int autoReconnectAttempt;

  const UiState({
    this.isOnline = false,
    this.connectionStatus = ConnectionStatus.disconnected,
    this.isLoading = false,
    this.connectingAccountId,
    this.remainingTime = '',
    this.activeUsername = '',
    this.error,
    this.wifiSignal,
    this.cellSignal,
    this.isTestingSpeed = false,
    this.speedMbps,
    this.isDeveloperModeEnabled = false,
    this.sessionDurationSecs = 0,
    this.remainingSecs = 0,
    this.currentCost = 0.0,
    this.remainingProgress = 0.0,
    this.themeMode = 0,
    this.rateInternational = 12.5,
    this.rateNational = 2.5,
    this.scheduledDisconnectTime = 0,
    this.gatewayIp,
    this.isAutoReconnecting = false,
    this.autoReconnectAttempt = 0,
  });

  UiState copyWith({
    bool? isOnline,
    ConnectionStatus? connectionStatus,
    bool? isLoading,
    int? connectingAccountId,
    bool clearConnectingAccountId = false,
    String? remainingTime,
    String? activeUsername,
    String? error,
    bool clearError = false,
    int? wifiSignal,
    bool clearWifiSignal = false,
    int? cellSignal,
    bool clearCellSignal = false,
    bool? isTestingSpeed,
    double? speedMbps,
    bool clearSpeedMbps = false,
    bool? isDeveloperModeEnabled,
    int? sessionDurationSecs,
    int? remainingSecs,
    double? currentCost,
    double? remainingProgress,
    int? themeMode,
    double? rateInternational,
    double? rateNational,
    int? scheduledDisconnectTime,
    String? gatewayIp,
    bool? isAutoReconnecting,
    int? autoReconnectAttempt,
  }) {
    return UiState(
      isOnline: isOnline ?? this.isOnline,
      connectionStatus: connectionStatus ?? this.connectionStatus,
      isLoading: isLoading ?? this.isLoading,
      connectingAccountId: clearConnectingAccountId
          ? null
          : (connectingAccountId ?? this.connectingAccountId),
      remainingTime: remainingTime ?? this.remainingTime,
      activeUsername: activeUsername ?? this.activeUsername,
      error: clearError ? null : (error ?? this.error),
      wifiSignal: clearWifiSignal ? null : (wifiSignal ?? this.wifiSignal),
      cellSignal: clearCellSignal ? null : (cellSignal ?? this.cellSignal),
      isTestingSpeed: isTestingSpeed ?? this.isTestingSpeed,
      speedMbps: clearSpeedMbps ? null : (speedMbps ?? this.speedMbps),
      isDeveloperModeEnabled:
          isDeveloperModeEnabled ?? this.isDeveloperModeEnabled,
      sessionDurationSecs: sessionDurationSecs ?? this.sessionDurationSecs,
      remainingSecs: remainingSecs ?? this.remainingSecs,
      currentCost: currentCost ?? this.currentCost,
      remainingProgress: remainingProgress ?? this.remainingProgress,
      themeMode: themeMode ?? this.themeMode,
      rateInternational: rateInternational ?? this.rateInternational,
      rateNational: rateNational ?? this.rateNational,
      scheduledDisconnectTime:
          scheduledDisconnectTime ?? this.scheduledDisconnectTime,
      gatewayIp: gatewayIp ?? this.gatewayIp,
      isAutoReconnecting: isAutoReconnecting ?? this.isAutoReconnecting,
      autoReconnectAttempt: autoReconnectAttempt ?? this.autoReconnectAttempt,
    );
  }
}

class NautaViewModel extends ChangeNotifier {
  final AccountRepository _repository = AccountRepository(AppDatabase.instance);
  final NetworkMonitor _networkMonitor = NetworkMonitor();
  SessionManager? _sessionManager;

  List<NautaAccount>? _accounts;
  List<NautaAccount>? get accounts => _accounts;

  NautaAccount? _lastConnectedAccount;
  NautaAccount? get lastConnectedAccount => _lastConnectedAccount;

  UiState _uiState = const UiState();
  UiState get uiState => _uiState;

  Timer? _tickingTimer;
  Timer? _autoReconnectTimer;
  bool _userInitiatedDisconnect = false;
  bool _isCheckingHealth = false;
  int _healthCheckCounter = 0;

  VoidCallback? onNavigateHomeFromShortcut;
  VoidCallback? onConnectionDropped;
  VoidCallback? onAutoReconnectSucceeded;
  VoidCallback? onAutoReconnectFailed;

  Future<void> initialize() async {
    _sessionManager = await SessionManager.getInstance();
    final sm = _sessionManager!;

    _networkMonitor.setNativeCallHandler(_handleNativeMethodCall);

    final gwIp = await _networkMonitor.getGatewayIp();

    _uiState = _uiState.copyWith(
      isDeveloperModeEnabled: sm.isDeveloperModeEnabled,
      themeMode: sm.themeMode,
      rateInternational: sm.rateInternational,
      rateNational: sm.rateNational,
      gatewayIp: gwIp,
    );
    notifyListeners();

    await _loadAccounts();

    if (sm.isOnline) {
      _uiState = _uiState.copyWith(
        isOnline: true,
        activeUsername: sm.activeUsername,
      );
      notifyListeners();
      _updateLastConnectedAccountFromActive(sm.activeUsername);
      _startTicking();
      await _networkMonitor.startConnectionService();
    }

    checkIfOnline();
    updateSignalStrengths();

    final initialShortcutId = await _networkMonitor.getInitialShortcutAccountId();
    if (initialShortcutId != null) {
      _connectFromShortcutId(initialShortcutId);
    }
  }

  void _updateLastConnectedAccountFromActive(String activeUser) {
    final list = _accounts ?? [];
    for (final acc in list) {
      if (acc.fullUsername == activeUser) {
        _lastConnectedAccount = acc;
        break;
      }
    }
  }

  Future<dynamic> _handleNativeMethodCall(MethodCall call) async {
    if (call.method == 'onNotificationDisconnect') {
      await disconnect();
    } else if (call.method == 'onShortcutConnect') {
      final accountId = call.arguments as int?;
      if (accountId != null) {
        _connectFromShortcutId(accountId);
      }
    }
  }

  void _connectFromShortcutId(int accountId) {
    final list = _accounts ?? [];
    NautaAccount? accountToConnect;
    for (final acc in list) {
      if (acc.id == accountId) {
        accountToConnect = acc;
        break;
      }
    }
    if (accountToConnect != null && !_uiState.isOnline && !_uiState.isLoading) {
      connect(accountToConnect);
      onNavigateHomeFromShortcut?.call();
    }
  }

  Future<void> _loadAccounts() async {
    final loaded = await _repository.getAllAccounts();
    _accounts = loaded;
    await _networkMonitor.updateShortcuts(loaded);
    notifyListeners();
  }

  void setThemeMode(int mode) {
    _sessionManager?.themeMode = mode;
    _uiState = _uiState.copyWith(themeMode: mode);
    notifyListeners();
  }

  void setRates(double international, double national) {
    _sessionManager?.rateInternational = international;
    _sessionManager?.rateNational = national;
    _uiState = _uiState.copyWith(
      rateInternational: international,
      rateNational: national,
    );
    notifyListeners();
  }

  void setDeveloperMode(bool enabled) {
    _sessionManager?.isDeveloperModeEnabled = enabled;
    _uiState = _uiState.copyWith(isDeveloperModeEnabled: enabled);
    notifyListeners();
  }

  Future<void> checkIfOnline() async {
    final sm = _sessionManager;
    if (sm == null) return;

    _uiState = _uiState.copyWith(isLoading: true);
    notifyListeners();

    final netStatus = await NautaClient.checkConnectionDetails();
    final isOnlineNow = netStatus == ConnectionStatus.national ||
        netStatus == ConnectionStatus.international;

    if (!isOnlineNow && sm.isOnline) {
      if (!_userInitiatedDisconnect && isDesktop) {
        _handleConnectionDrop();
        return;
      } else {
        await sm.clearSession();
        await _networkMonitor.stopConnectionService();
        _tickingTimer?.cancel();
      }
    }

    _uiState = _uiState.copyWith(
      isOnline: isOnlineNow,
      connectionStatus: netStatus,
      isLoading: false,
    );
    notifyListeners();

    if (isOnlineNow) {
      if (sm.activeUsername.isNotEmpty) {
        await _updateRemainingTime(sm.activeUsername);
        _startTicking();
        await _networkMonitor.startConnectionService();
      }
    }
  }

  void refreshStatus() {
    checkIfOnline();
    updateSignalStrengths();
  }

  Future<void> updateSignalStrengths() async {
    final wifi = await _networkMonitor.getWifiSignalStrength();
    final cell = _networkMonitor.getCellularSignalStrength();
    final gwIp = await _networkMonitor.getGatewayIp();
    _uiState = _uiState.copyWith(
      wifiSignal: wifi,
      clearWifiSignal: wifi == null,
      cellSignal: cell,
      clearCellSignal: cell == null,
      gatewayIp: gwIp,
    );
    notifyListeners();
  }

  Future<void> runSpeedTest() async {
    _uiState = _uiState.copyWith(isTestingSpeed: true, clearSpeedMbps: true);
    notifyListeners();

    final speed = await _networkMonitor.testSpeed();
    _uiState = _uiState.copyWith(isTestingSpeed: false, speedMbps: speed);
    notifyListeners();
  }

  Future<void> saveAccount({
    int? id,
    required String username,
    required String domain,
    required String pass,
    required String iconName,
    required int avatarColor,
  }) async {
    await _repository.insert(
      NautaAccount(
        id: id ?? 0,
        username: username,
        domain: domain,
        passwordEncrypted: pass,
        iconName: iconName,
        avatarColor: avatarColor,
      ),
    );
    await _loadAccounts();
  }

  Future<void> deleteAccount(NautaAccount account) async {
    if (account.id != null) {
      await _repository.deleteById(account.id!);
      await _loadAccounts();
    }
  }

  Future<void> connect(NautaAccount account) async {
    final sm = _sessionManager;
    if (sm == null) return;

    _userInitiatedDisconnect = false;
    _autoReconnectTimer?.cancel();
    _lastConnectedAccount = account;

    _uiState = _uiState.copyWith(
      isLoading: true,
      clearError: true,
      connectingAccountId: account.id,
      isAutoReconnecting: false,
      autoReconnectAttempt: 0,
    );
    notifyListeners();

    try {
      final fullUser = account.fullUsername;
      final success = await NautaClient.connect(
        fullUser,
        account.passwordEncrypted,
        sm,
      );

      if (success) {
        if (account.id != null) {
          await _repository.markAsUsed(account.id!);
          await _loadAccounts();
        }
        _uiState = _uiState.copyWith(
          isOnline: true,
          isLoading: false,
          clearConnectingAccountId: true,
          activeUsername: fullUser,
        );
        notifyListeners();

        await _updateRemainingTime(fullUser);
        _startTicking();
        await _networkMonitor.startConnectionService();
      } else {
        _uiState = _uiState.copyWith(
          isOnline: false,
          isLoading: false,
          clearConnectingAccountId: true,
        );
        notifyListeners();
      }
    } catch (e) {
      final errMsg = e is NautaException ? e.message : e.toString();
      _uiState = _uiState.copyWith(
        isLoading: false,
        clearConnectingAccountId: true,
        error: errMsg.isNotEmpty ? errMsg : 'Error al conectar',
      );
      notifyListeners();
    }
  }

  Future<void> disconnect() async {
    final sm = _sessionManager;
    if (sm == null) return;

    _userInitiatedDisconnect = true;
    _autoReconnectTimer?.cancel();

    _uiState = _uiState.copyWith(
      isLoading: true,
      clearError: true,
      isAutoReconnecting: false,
      autoReconnectAttempt: 0,
    );
    notifyListeners();

    try {
      final activeUser = sm.activeUsername;
      if (activeUser.isNotEmpty) {
        await NautaClient.disconnect(activeUser, sm);
      } else {
        final firstAccount =
            (_accounts != null && _accounts!.isNotEmpty) ? _accounts!.first : null;
        if (firstAccount != null) {
          await NautaClient.disconnect(firstAccount.fullUsername, sm);
        } else {
          await NautaClient.disconnect('', sm);
        }
      }

      _tickingTimer?.cancel();
      await _networkMonitor.stopConnectionService();
      _uiState = _uiState.copyWith(
        isOnline: false,
        isLoading: false,
        remainingTime: '',
        activeUsername: '',
      );
      notifyListeners();
    } catch (e) {
      final errMsg = e is NautaException ? e.message : e.toString();
      _tickingTimer?.cancel();
      _uiState = _uiState.copyWith(
        isLoading: false,
        isOnline: false,
        error: errMsg.isNotEmpty ? errMsg : 'Error al desconectar',
      );
      notifyListeners();
    }
  }

  Future<void> _updateRemainingTime(String username) async {
    final sm = _sessionManager;
    if (sm == null) return;
    try {
      final time = await NautaClient.getRemainingTime(username, sm);
      _uiState = _uiState.copyWith(remainingTime: time);
      notifyListeners();
    } catch (_) {
      // Ignore
    }
  }

  void _startTicking() {
    _tickingTimer?.cancel();
    _healthCheckCounter = 0;
    _tickingTimer = Timer.periodic(const Duration(seconds: 1), (timer) async {
      final sm = _sessionManager;
      if (sm == null || !sm.isOnline) {
        timer.cancel();
        _uiState = _uiState.copyWith(
          isOnline: false,
          connectionStatus: ConnectionStatus.disconnected,
          isLoading: false,
          remainingTime: '',
          activeUsername: '',
        );
        notifyListeners();
        return;
      }

      final now = DateTime.now().millisecondsSinceEpoch;
      final start = sm.sessionStartTime;
      final schedTime = sm.scheduledDisconnectTime;

      if (schedTime > 0 && now >= schedTime) {
        sm.scheduledDisconnectTime = 0;
        final user = sm.activeUsername;
        if (user.isNotEmpty) {
          await NautaClient.disconnect(user, sm);
        }
        await _networkMonitor.stopConnectionService();
        timer.cancel();
        _uiState = _uiState.copyWith(
          isOnline: false,
          connectionStatus: ConnectionStatus.disconnected,
          isLoading: false,
          remainingTime: '',
          activeUsername: '',
          scheduledDisconnectTime: 0,
        );
        notifyListeners();
        return;
      }

      if (start > 0) {
        final durationSecs = (now - start) ~/ 1000;
        final initialRem = sm.initialRemainingSeconds;
        final remainingSecs =
            initialRem > 0 ? max(0, initialRem - durationSecs) : 0;

        final isInternational = sm.activeUsername.endsWith('.com.cu');
        final rate =
            isInternational ? sm.rateInternational : sm.rateNational;
        final cost = (durationSecs / 3600.0) * rate;
        final progress =
            initialRem > 0 ? remainingSecs.toDouble() / initialRem.toDouble() : 0.0;

        _uiState = _uiState.copyWith(
          sessionDurationSecs: durationSecs,
          remainingSecs: remainingSecs,
          currentCost: cost,
          remainingProgress: progress,
          scheduledDisconnectTime: schedTime,
        );
        notifyListeners();

        // Desktop periodic health check (every 10 seconds)
        if (isDesktop &&
            !_isCheckingHealth &&
            !_uiState.isAutoReconnecting &&
            !_userInitiatedDisconnect) {
          _healthCheckCounter++;
          if (_healthCheckCounter >= 10) {
            _healthCheckCounter = 0;
            _performHealthCheck();
          }
        }

        // Update Foreground Notification matching ConnectionService.kt
        final durationStr = formatTime(durationSecs);
        final remainingStr = formatTime(remainingSecs);
        final costStr = '${cost.toStringAsFixed(2)} CUP';
        var notificationText =
            'Tiempo: $durationStr | Restante: $remainingStr\nCosto aprox: $costStr';
        if (schedTime > 0) {
          final schedRemaining = (schedTime - now) ~/ 1000;
          if (schedRemaining > 0) {
            notificationText +=
                '\nAuto-desconexión en: ${formatTime(schedRemaining)}';
          }
        }
        await _networkMonitor.updateConnectionNotification(
          sm.activeUsername,
          notificationText,
        );
      }
    });
  }

  Future<void> _performHealthCheck() async {
    if (!_uiState.isOnline ||
        _isCheckingHealth ||
        _uiState.isAutoReconnecting ||
        _userInitiatedDisconnect) {
      return;
    }
    _isCheckingHealth = true;
    try {
      final netStatus = await NautaClient.checkConnectionDetails();
      final isStillOnline = netStatus == ConnectionStatus.national ||
          netStatus == ConnectionStatus.international;
      if (!isStillOnline && _uiState.isOnline && !_userInitiatedDisconnect) {
        _handleConnectionDrop();
      }
    } catch (_) {
      if (_uiState.isOnline && !_userInitiatedDisconnect) {
        _handleConnectionDrop();
      }
    } finally {
      _isCheckingHealth = false;
    }
  }

  Future<void> _handleConnectionDrop() async {
    if (_uiState.isAutoReconnecting || _userInitiatedDisconnect) return;

    _tickingTimer?.cancel();
    final sm = _sessionManager;
    if (sm != null) {
      await sm.clearSession();
      await _networkMonitor.stopConnectionService();
    }

    _uiState = _uiState.copyWith(
      isOnline: false,
      connectionStatus: ConnectionStatus.disconnected,
      isLoading: false,
      remainingTime: '',
      activeUsername: '',
      isAutoReconnecting: true,
      autoReconnectAttempt: 0,
    );
    notifyListeners();

    onConnectionDropped?.call();

    _startAutoReconnect();
  }

  void _startAutoReconnect() {
    if (_userInitiatedDisconnect) {
      _uiState = _uiState.copyWith(isAutoReconnecting: false);
      notifyListeners();
      return;
    }

    NautaAccount? accountToReconnect = _lastConnectedAccount;
    if (accountToReconnect == null &&
        _accounts != null &&
        _accounts!.isNotEmpty) {
      accountToReconnect = _accounts!.first;
    }

    if (accountToReconnect == null) {
      _uiState = _uiState.copyWith(isAutoReconnecting: false);
      notifyListeners();
      return;
    }

    const backoffDelays = [5, 10, 20, 40, 60];
    final currentAttempt = _uiState.autoReconnectAttempt;

    if (currentAttempt >= backoffDelays.length) {
      _uiState = _uiState.copyWith(isAutoReconnecting: false);
      notifyListeners();
      onAutoReconnectFailed?.call();
      return;
    }

    final delaySecs = backoffDelays[currentAttempt];
    _autoReconnectTimer?.cancel();
    _autoReconnectTimer = Timer(Duration(seconds: delaySecs), () async {
      if (_userInitiatedDisconnect || !_uiState.isAutoReconnecting) return;

      _uiState = _uiState.copyWith(
        isLoading: true,
        autoReconnectAttempt: currentAttempt + 1,
      );
      notifyListeners();

      try {
        final sm = _sessionManager;
        if (sm == null) {
          _startAutoReconnect();
          return;
        }

        final fullUser = accountToReconnect!.fullUsername;
        final success = await NautaClient.connect(
          fullUser,
          accountToReconnect.passwordEncrypted,
          sm,
        );

        if (success) {
          _lastConnectedAccount = accountToReconnect;
          _uiState = _uiState.copyWith(
            isOnline: true,
            isLoading: false,
            isAutoReconnecting: false,
            autoReconnectAttempt: 0,
            activeUsername: fullUser,
          );
          notifyListeners();

          await _updateRemainingTime(fullUser);
          _startTicking();
          await _networkMonitor.startConnectionService();

          onAutoReconnectSucceeded?.call();
        } else {
          _uiState = _uiState.copyWith(isLoading: false);
          notifyListeners();
          _startAutoReconnect();
        }
      } catch (_) {
        _uiState = _uiState.copyWith(isLoading: false);
        notifyListeners();
        _startAutoReconnect();
      }
    });
  }

  void scheduleDisconnect(int timeMillis) {
    _sessionManager?.scheduledDisconnectTime = timeMillis;
    _uiState = _uiState.copyWith(scheduledDisconnectTime: timeMillis);
    notifyListeners();
  }

  void cancelScheduledDisconnect() {
    _sessionManager?.scheduledDisconnectTime = 0;
    _uiState = _uiState.copyWith(scheduledDisconnectTime: 0);
    notifyListeners();
  }

  void clearError() {
    _uiState = _uiState.copyWith(clearError: true);
    notifyListeners();
  }

  @override
  void dispose() {
    _tickingTimer?.cancel();
    _autoReconnectTimer?.cancel();
    super.dispose();
  }
}
