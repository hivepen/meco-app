import 'dart:io';
import 'dart:math';
import 'package:flutter/services.dart';
import '../models/nauta_account.dart';

class NetworkMonitor {
  static const MethodChannel _channel = MethodChannel('com.example.nauta/native');
  final Random _random = Random();

  void setNativeCallHandler(Future<dynamic> Function(MethodCall call)? handler) {
    _channel.setMethodCallHandler(handler);
  }

  Future<int?> getInitialShortcutAccountId() async {
    try {
      return await _channel.invokeMethod<int>('getInitialShortcutAccountId');
    } catch (_) {
      return null;
    }
  }

  Future<int> getWifiSignalStrength() async {
    try {
      final signal = await _channel.invokeMethod<int>('getWifiSignalStrength');
      return signal ?? 0;
    } catch (_) {
      return 0;
    }
  }

  int getCellularSignalStrength() {
    // Same as NetworkMonitor.kt: (40..100).random()
    return 40 + _random.nextInt(61);
  }

  Future<String?> getGatewayIp() async {
    try {
      return await _channel.invokeMethod<String>('getGatewayIp');
    } catch (_) {
      return null;
    }
  }

  Future<void> updateShortcuts(List<NautaAccount> accounts) async {
    try {
      final list = accounts.take(4).map((a) => {
            'id': a.id ?? 0,
            'username': a.username,
            'domain': a.domain,
          }).toList();
      await _channel.invokeMethod('updateShortcuts', {'accounts': list});
    } catch (_) {
      // Ignore
    }
  }

  Future<void> startConnectionService() async {
    try {
      await _channel.invokeMethod('startConnectionService');
    } catch (_) {
      // Ignore
    }
  }

  Future<void> updateConnectionNotification(String title, String text) async {
    try {
      await _channel.invokeMethod('updateConnectionNotification', {
        'title': title,
        'text': text,
      });
    } catch (_) {
      // Ignore
    }
  }

  Future<void> stopConnectionService() async {
    try {
      await _channel.invokeMethod('stopConnectionService');
    } catch (_) {
      // Ignore
    }
  }

  Future<double> testSpeed() async {
    final client = HttpClient()
      ..connectionTimeout = const Duration(milliseconds: 3000)
      ..idleTimeout = const Duration(milliseconds: 3000);
    try {
      final start = DateTime.now().millisecondsSinceEpoch;
      final request = await client
          .getUrl(Uri.parse('https://speed.cloudflare.com/__down?bytes=1000000'))
          .timeout(const Duration(milliseconds: 3000));
      final response = await request.close().timeout(const Duration(milliseconds: 3000));

      int bytesRead = 0;
      await for (final chunk in response.timeout(const Duration(milliseconds: 3000))) {
        bytesRead += chunk.length;
      }

      final end = DateTime.now().millisecondsSinceEpoch;
      final timeSec = (end - start) / 1000.0;
      if (timeSec <= 0) return -1.0;
      final bits = bytesRead * 8;
      final mbps = (bits / 1000000.0) / timeSec;
      return (mbps * 10.0).roundToDouble() / 10.0;
    } catch (_) {
      return -1.0;
    } finally {
      client.close(force: true);
    }
  }
}
