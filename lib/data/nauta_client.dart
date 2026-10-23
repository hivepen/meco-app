import 'dart:io';
import 'package:html/parser.dart' as html_parser;
import 'package:http/http.dart' as http;
import 'package:http/io_client.dart';
import '../models/connection_status.dart';
import 'session_manager.dart';

class StoredCookie {
  final String name;
  final String value;
  final DateTime? expiresAt;

  StoredCookie({
    required this.name,
    required this.value,
    this.expiresAt,
  });

  bool get isValid {
    if (expiresAt == null) return true;
    return expiresAt!.isAfter(DateTime.now());
  }
}

class MemoryCookieJar {
  final Map<String, List<StoredCookie>> _cookieStore = {};

  void saveFromResponse(Uri url, Map<String, String> headers) {
    final host = url.host;
    final setCookieHeader = headers['set-cookie'];
    if (setCookieHeader == null || setCookieHeader.isEmpty) return;

    final currentCookies = _cookieStore[host] ?? <StoredCookie>[];

    // Split multiple Set-Cookie headers if combined by comma (avoiding commas in Expires date)
    final cookieStrings = setCookieHeader.split(RegExp(r',(?=[^;]+?=)'));
    for (final rawCookie in cookieStrings) {
      try {
        final cookie = Cookie.fromSetCookieValue(rawCookie.trim());
        currentCookies.removeWhere((c) => c.name == cookie.name);
        currentCookies.add(
          StoredCookie(
            name: cookie.name,
            value: cookie.value,
            expiresAt: cookie.expires,
          ),
        );
      } catch (_) {
        // Fallback manual parse if Cookie.fromSetCookieValue fails on non-standard portal cookie
        final firstPart = rawCookie.split(';').first.trim();
        final eqIdx = firstPart.indexOf('=');
        if (eqIdx > 0) {
          final name = firstPart.substring(0, eqIdx).trim();
          final value = firstPart.substring(eqIdx + 1).trim();
          currentCookies.removeWhere((c) => c.name == name);
          currentCookies.add(StoredCookie(name: name, value: value));
        }
      }
    }
    _cookieStore[host] = currentCookies;
  }

  String? loadCookieHeader(Uri url) {
    final cookies = _cookieStore[url.host] ?? <StoredCookie>[];
    final validCookies = cookies.where((c) => c.isValid).toList();
    _cookieStore[url.host] = validCookies;
    if (validCookies.isEmpty) return null;
    return validCookies.map((c) => '${c.name}=${c.value}').join('; ');
  }

  void clear() {
    _cookieStore.clear();
  }
}

class NautaException implements Exception {
  final String message;
  NautaException(this.message);

  @override
  String toString() => message;
}

class _RedirectResponse {
  final http.Response response;
  final Uri finalUri;

  _RedirectResponse(this.response, this.finalUri);
}

class NautaClient {
  static const String _loginUrl = 'https://secure.etecsa.net:8443';
  static const String _queryUrl = 'https://secure.etecsa.net:8443/EtecsaQueryServlet';
  static const String _logoutUrlBase = 'https://secure.etecsa.net:8443/LogoutServlet';
  static const String _checkPage = 'http://www.cubadebate.cu/';

  static final MemoryCookieJar _cookieJar = MemoryCookieJar();

  static http.Client _createHttpClient(Duration timeout) {
    final ioHttpClient = HttpClient()..connectionTimeout = timeout;
    return IOClient(ioHttpClient);
  }

  static Future<_RedirectResponse> _sendWithCookies(
    http.Client client, {
    required String method,
    required Uri uri,
    Map<String, String>? bodyFields,
    Duration timeout = const Duration(seconds: 15),
  }) async {
    Uri currentUri = uri;
    String currentMethod = method;
    Map<String, String>? currentBody = bodyFields;
    int redirectCount = 0;

    while (true) {
      final request = http.Request(currentMethod, currentUri);
      request.followRedirects = false;

      final cookieHeader = _cookieJar.loadCookieHeader(currentUri);
      if (cookieHeader != null) {
        request.headers['Cookie'] = cookieHeader;
      }

      if (currentMethod == 'POST' && currentBody != null) {
        request.bodyFields = currentBody;
      }

      final streamedResponse = await client.send(request).timeout(timeout);
      final response = await http.Response.fromStream(streamedResponse);

      _cookieJar.saveFromResponse(currentUri, response.headers);

      final isRedirect = response.statusCode == 301 ||
          response.statusCode == 302 ||
          response.statusCode == 303 ||
          response.statusCode == 307 ||
          response.statusCode == 308;

      if (isRedirect && redirectCount < 10) {
        final location = response.headers['location'];
        if (location == null) {
          return _RedirectResponse(response, currentUri);
        }
        currentUri = currentUri.resolve(location);
        if (response.statusCode == 301 ||
            response.statusCode == 302 ||
            response.statusCode == 303) {
          currentMethod = 'GET';
          currentBody = null;
        }
        redirectCount++;
        continue;
      }

      return _RedirectResponse(response, currentUri);
    }
  }

  static Future<ConnectionStatus> checkConnectionDetails() async {
    final quickClient = _createHttpClient(const Duration(seconds: 5));
    try {
      // First check Google 204 for international (fastest indicator of full net)
      try {
        final intResponse = await quickClient
            .get(Uri.parse('http://clients3.google.com/generate_204'))
            .timeout(const Duration(seconds: 5));
        if (intResponse.statusCode == 204 ||
            (intResponse.statusCode >= 200 && intResponse.statusCode < 300)) {
          return ConnectionStatus.international;
        }
      } catch (_) {
        // Ignore, means no international
      }

      // Check Cubadebate for national
      try {
        final natResponse = await quickClient
            .get(Uri.parse('http://www.cubadebate.cu/'))
            .timeout(const Duration(seconds: 5));
        final natBody = natResponse.body;
        if (!natBody.contains('secure.etecsa.net')) {
          return ConnectionStatus.national;
        }
      } catch (_) {
        // Ignore, might be disconnected or ADSL down
      }

      // Check captive portal reachability
      try {
        final cpResponse = await quickClient
            .get(Uri.parse(_loginUrl))
            .timeout(const Duration(seconds: 5));
        if (cpResponse.statusCode >= 200 && cpResponse.statusCode < 300) {
          return ConnectionStatus.disconnected;
        }
      } catch (_) {
        return ConnectionStatus.noAdsl;
      }

      return ConnectionStatus.noNetwork;
    } catch (_) {
      return ConnectionStatus.noNetwork;
    } finally {
      quickClient.close();
    }
  }

  static Future<bool> isOnline() async {
    final client = _createHttpClient(const Duration(seconds: 15));
    try {
      final result = await _sendWithCookies(
        client,
        method: 'GET',
        uri: Uri.parse(_checkPage),
      );
      final content = result.response.body;
      return !content.contains('secure.etecsa.net');
    } catch (_) {
      return false;
    } finally {
      client.close();
    }
  }

  static Future<bool> connect(
    String user,
    String pass,
    SessionManager sessionManager,
  ) async {
    final client = _createHttpClient(const Duration(seconds: 15));
    try {
      _cookieJar.clear();
      final cleanUser = user.trim();

      var res = await _sendWithCookies(
        client,
        method: 'GET',
        uri: Uri.parse(_loginUrl),
      );
      if (res.response.statusCode < 200 || res.response.statusCode >= 300) {
        throw NautaException('Failed to load initial page');
      }

      var body = res.response.body;
      var document = html_parser.parse(body);
      const actionUrl = _loginUrl;

      final initialInputs = <String, String>{};
      for (final element in document.querySelectorAll('input[name]')) {
        final name = element.attributes['name'];
        if (name != null) {
          initialInputs[name] = element.attributes['value'] ?? '';
        }
      }

      res = await _sendWithCookies(
        client,
        method: 'POST',
        uri: Uri.parse(actionUrl),
        bodyFields: initialInputs,
      );
      body = res.response.body;
      document = html_parser.parse(body);

      final form = document.getElementById('formulario');
      if (form == null) {
        throw NautaException('Formulario no encontrado');
      }

      final loginAction = form.attributes['action'] ?? '';
      sessionManager.loginAction = loginAction;

      final formInputs = <String, String>{};
      for (final element in form.querySelectorAll('input[name]')) {
        final name = element.attributes['name'];
        if (name != null) {
          formInputs[name] = element.attributes['value'] ?? '';
        }
      }

      final csrfhw = formInputs['CSRFHW'];
      final wlanuserip = formInputs['wlanuserip'];

      if (csrfhw == null || wlanuserip == null) {
        throw NautaException('CSRFHW or wlanuserip not found');
      }

      sessionManager.csrfhw = csrfhw;
      sessionManager.wlanuserip = wlanuserip;

      final postFields = <String, String>{};
      formInputs.forEach((k, v) {
        if (k != 'username' && k != 'password') {
          postFields[k] = v;
        }
      });
      postFields['username'] = cleanUser;
      postFields['password'] = pass;

      final loginUri = Uri.parse(_loginUrl).resolve(loginAction);
      res = await _sendWithCookies(
        client,
        method: 'POST',
        uri: loginUri,
        bodyFields: postFields,
      );
      body = res.response.body;

      if (res.response.statusCode < 200 || res.response.statusCode >= 300) {
        throw NautaException('Login failed: ${res.response.statusCode}');
      }

      if (!res.finalUri.toString().contains('online.do')) {
        final scripts = html_parser.parse(body).querySelectorAll('script');
        final scriptText = scripts.isNotEmpty ? scripts.last.innerHtml : '';
        final alertMatch = RegExp(r'alert\("(.*?)"\)').firstMatch(scriptText);
        var reason = alertMatch?.group(1) ?? 'Credenciales invalidas o error';

        final lowerReason = reason.toLowerCase();
        if (lowerReason.contains('ya está conectado') ||
            lowerReason.contains('already connected')) {
          reason =
              'Ya existe una sesión activa en este enrutador. Alguien más (o tú en otra cuenta) ya está conectado. Verifica el estado de la red.';
        }

        throw NautaException('Login failed: $reason');
      }

      final uuidMatch = RegExp(r'ATTRIBUTE_UUID=(\w+)&CSRFHW=').firstMatch(body);
      final attributeUuid = uuidMatch?.group(1);
      if (attributeUuid == null) {
        throw NautaException('UUID no encontrado');
      }

      sessionManager.attributeUuid = attributeUuid;
      sessionManager.isOnline = true;
      sessionManager.activeUsername = cleanUser;
      sessionManager.sessionStartTime = DateTime.now().millisecondsSinceEpoch;

      return true;
    } finally {
      client.close();
    }
  }

  static Future<bool> disconnect(
    String user,
    SessionManager sessionManager,
  ) async {
    final csrfhw = sessionManager.csrfhw;
    final attributeUuid = sessionManager.attributeUuid;
    final wlanuserip = sessionManager.wlanuserip;

    if (csrfhw == null || attributeUuid == null || wlanuserip == null) {
      await sessionManager.clearSession();
      return true;
    }

    final client = _createHttpClient(const Duration(seconds: 15));
    try {
      final url =
          '$_logoutUrlBase?CSRFHW=$csrfhw&username=$user&ATTRIBUTE_UUID=$attributeUuid&wlanuserip=$wlanuserip';
      final res = await _sendWithCookies(
        client,
        method: 'POST',
        uri: Uri.parse(url),
        bodyFields: const {},
      );
      final body = res.response.body;

      final success = body.toUpperCase().contains('SUCCESS');
      if (success) {
        await sessionManager.clearSession();
      }
      return success;
    } catch (_) {
      await sessionManager.clearSession();
      return true;
    } finally {
      client.close();
    }
  }

  static Future<String> getRemainingTime(
    String user,
    SessionManager sessionManager,
  ) async {
    final attributeUuid = sessionManager.attributeUuid;
    final csrfhw = sessionManager.csrfhw;
    final wlanuserip = sessionManager.wlanuserip;

    if (attributeUuid == null || csrfhw == null || wlanuserip == null) {
      throw NautaException('No session');
    }

    final client = _createHttpClient(const Duration(seconds: 15));
    try {
      final formBody = <String, String>{
        'op': 'getLeftTime',
        'ATTRIBUTE_UUID': attributeUuid,
        'CSRFHW': csrfhw,
        'wlanuserip': wlanuserip,
        'username': user,
      };

      final res = await _sendWithCookies(
        client,
        method: 'POST',
        uri: Uri.parse(_queryUrl),
        bodyFields: formBody,
      );
      final body = res.response.body;

      // Expected format: something like "01:20:30"
      if (body.contains(':')) {
        final parts = body.trim().split(':');
        if (parts.length == 3) {
          final h = int.tryParse(parts[0]) ?? 0;
          final m = int.tryParse(parts[1]) ?? 0;
          final s = int.tryParse(parts[2]) ?? 0;
          sessionManager.initialRemainingSeconds = h * 3600 + m * 60 + s;
        }
      }

      return body;
    } catch (_) {
      return 'Error';
    } finally {
      client.close();
    }
  }
}
