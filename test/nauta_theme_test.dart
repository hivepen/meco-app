import 'package:flutter/foundation.dart';
import 'package:material_ui/material_ui.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:meco/ui/nauta_theme.dart';

void main() {
  test('NautaTheme on Android keeps original seed-based surface colors', () {
    debugDefaultTargetPlatformOverride = TargetPlatform.android;

    final lightScheme = NautaTheme.lightTheme().colorScheme;
    final darkScheme = NautaTheme.darkTheme().colorScheme;

    expect(lightScheme.primary, equals(const Color(0xFF5A78FF)));
    expect(darkScheme.primary, equals(const Color(0xFF829FFF)));

    debugDefaultTargetPlatformOverride = null;
  });

  test('NautaTheme on macOS neutralizes surface colors to gray', () {
    debugDefaultTargetPlatformOverride = TargetPlatform.macOS;

    final lightScheme = NautaTheme.lightTheme().colorScheme;
    final darkScheme = NautaTheme.darkTheme().colorScheme;

    // Primary accents stay blue
    expect(lightScheme.primary, equals(const Color(0xFF5A78FF)));
    expect(darkScheme.primary, equals(const Color(0xFF829FFF)));

    // Surfaces are neutralized grays
    expect(lightScheme.surface, equals(const Color(0xFFF6F6F6)));
    expect(lightScheme.surfaceContainer, equals(const Color(0xFFEBEBEB)));

    expect(darkScheme.surface, equals(const Color(0xFF1E1E1E)));
    expect(darkScheme.surfaceContainer, equals(const Color(0xFF282828)));

    debugDefaultTargetPlatformOverride = null;
  });
}
