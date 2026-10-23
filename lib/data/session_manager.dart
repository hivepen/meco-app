import 'package:shared_preferences/shared_preferences.dart';

class SessionManager {
  static SessionManager? _instance;
  final SharedPreferences _prefs;

  SessionManager._(this._prefs);

  static Future<SessionManager> getInstance() async {
    if (_instance != null) return _instance!;
    final prefs = await SharedPreferences.getInstance();
    _instance = SessionManager._(prefs);
    return _instance!;
  }

  // Developer Mode (from meco_prefs in NautaViewModel.kt)
  bool get isDeveloperModeEnabled => _prefs.getBool('dev_mode') ?? false;
  set isDeveloperModeEnabled(bool value) => _prefs.setBool('dev_mode', value);

  // Theme (0=System, 1=Light, 2=Dark)
  int get themeMode => _prefs.getInt('theme_mode') ?? 0;
  set themeMode(int value) => _prefs.setInt('theme_mode', value);

  // Tariffs
  double get rateInternational => _prefs.getDouble('rate_international') ?? 12.5;
  set rateInternational(double value) => _prefs.setDouble('rate_international', value);

  double get rateNational => _prefs.getDouble('rate_national') ?? 2.5;
  set rateNational(double value) => _prefs.setDouble('rate_national', value);

  // Active session logic
  bool get isOnline => _prefs.getBool('is_online') ?? false;
  set isOnline(bool value) => _prefs.setBool('is_online', value);

  String get activeUsername => _prefs.getString('active_username') ?? '';
  set activeUsername(String value) => _prefs.setString('active_username', value);

  // Session Data
  String? get csrfhw => _prefs.getString('csrfhw');
  set csrfhw(String? value) {
    if (value == null) {
      _prefs.remove('csrfhw');
    } else {
      _prefs.setString('csrfhw', value);
    }
  }

  String? get wlanuserip => _prefs.getString('wlanuserip');
  set wlanuserip(String? value) {
    if (value == null) {
      _prefs.remove('wlanuserip');
    } else {
      _prefs.setString('wlanuserip', value);
    }
  }

  String? get attributeUuid => _prefs.getString('attributeUuid');
  set attributeUuid(String? value) {
    if (value == null) {
      _prefs.remove('attributeUuid');
    } else {
      _prefs.setString('attributeUuid', value);
    }
  }

  String? get loginAction => _prefs.getString('loginAction');
  set loginAction(String? value) {
    if (value == null) {
      _prefs.remove('loginAction');
    } else {
      _prefs.setString('loginAction', value);
    }
  }

  // Time tracking
  int get sessionStartTime => _prefs.getInt('sessionStartTime') ?? 0;
  set sessionStartTime(int value) => _prefs.setInt('sessionStartTime', value);

  int get initialRemainingSeconds => _prefs.getInt('initialRemainingSeconds') ?? 0;
  set initialRemainingSeconds(int value) =>
      _prefs.setInt('initialRemainingSeconds', value);

  int get scheduledDisconnectTime => _prefs.getInt('scheduledDisconnectTime') ?? 0;
  set scheduledDisconnectTime(int value) =>
      _prefs.setInt('scheduledDisconnectTime', value);

  Future<void> clearSession() async {
    await _prefs.remove('is_online');
    await _prefs.remove('active_username');
    await _prefs.remove('csrfhw');
    await _prefs.remove('wlanuserip');
    await _prefs.remove('attributeUuid');
    await _prefs.remove('loginAction');
    await _prefs.remove('sessionStartTime');
    await _prefs.remove('initialRemainingSeconds');
    await _prefs.remove('scheduledDisconnectTime');
  }
}
