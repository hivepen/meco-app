import 'package:flutter/foundation.dart';
import 'package:material_ui/material_ui.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:meco/state/nauta_view_model.dart';
import 'package:meco/ui/adaptive/meco_dialog.dart';
import 'package:meco/ui/app_icons.dart';
import 'package:meco/ui/settings_screen.dart';

void main() {
  testWidgets('showMecoDialog rates dialog dismisses on Cancelar (macOS)', (WidgetTester tester) async {
    debugDefaultTargetPlatformOverride = TargetPlatform.macOS;

    final intController = TextEditingController(text: '12.5');
    final natController = TextEditingController(text: '2.5');

    await tester.pumpWidget(
      MaterialApp(
        home: Scaffold(
          body: Builder(
            builder: (context) {
              return ElevatedButton(
                onPressed: () {
                  showMecoDialog(
                    context: context,
                    title: const Text('Configurar Tarifas'),
                    icon: Icon(AppIcons.edit, size: 48),
                    content: Column(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        TextField(
                          controller: intController,
                          decoration: const InputDecoration(labelText: 'Internacional'),
                        ),
                        TextField(
                          controller: natController,
                          decoration: const InputDecoration(labelText: 'Nacional'),
                        ),
                      ],
                    ),
                    actions: [
                      TextButton(
                        onPressed: null,
                        child: const Text('Cancelar'),
                      ),
                      TextButton(
                        onPressed: () {},
                        child: const Text('Guardar'),
                      ),
                    ],
                  );
                },
                child: const Text('Open Rates Dialog'),
              );
            },
          ),
        ),
      ),
    );

    await tester.tap(find.text('Open Rates Dialog'));
    await tester.pumpAndSettle();

    expect(find.text('Configurar Tarifas'), findsOneWidget);

    // Tap Cancelar and assert dialog actually closes
    await tester.tap(find.text('Cancelar'));
    await tester.pumpAndSettle();

    expect(find.text('Configurar Tarifas'), findsNothing);

    debugDefaultTargetPlatformOverride = null;
  });

  testWidgets('showMecoDialog rates dialog dismisses on Guardar and runs callback (macOS)', (WidgetTester tester) async {
    debugDefaultTargetPlatformOverride = TargetPlatform.macOS;

    bool saved = false;

    await tester.pumpWidget(
      MaterialApp(
        home: Scaffold(
          body: Builder(
            builder: (context) {
              return ElevatedButton(
                onPressed: () {
                  showMecoDialog(
                    context: context,
                    title: const Text('Configurar Tarifas'),
                    icon: Icon(AppIcons.edit, size: 48),
                    content: const Text('Content'),
                    actions: [
                      TextButton(
                        onPressed: null,
                        child: const Text('Cancelar'),
                      ),
                      TextButton(
                        onPressed: () {
                          saved = true;
                        },
                        child: const Text('Guardar'),
                      ),
                    ],
                  );
                },
                child: const Text('Open Rates Dialog'),
              );
            },
          ),
        ),
      ),
    );

    await tester.tap(find.text('Open Rates Dialog'));
    await tester.pumpAndSettle();

    expect(find.text('Configurar Tarifas'), findsOneWidget);

    // Tap Guardar and assert callback ran and dialog closed
    await tester.tap(find.text('Guardar'));
    await tester.pumpAndSettle();

    expect(saved, isTrue);
    expect(find.text('Configurar Tarifas'), findsNothing);

    debugDefaultTargetPlatformOverride = null;
  });

  testWidgets('SettingsScreen at wide width (>= 720) renders split view and handles rates dialog', (WidgetTester tester) async {
    debugDefaultTargetPlatformOverride = TargetPlatform.macOS;

    tester.view.physicalSize = const Size(1000, 800);
    tester.view.devicePixelRatio = 1.0;

    double savedIntl = 0.0;
    double savedNatl = 0.0;

    await tester.pumpWidget(
      MaterialApp(
        home: Scaffold(
          body: SettingsScreen(
            uiState: const UiState(
              rateInternational: 12.5,
              rateNational: 2.5,
              themeMode: 0,
            ),
            onDeveloperModeChanged: (_) {},
            onThemeModeChanged: (_) {},
            onRatesChanged: (intl, natl) {
              savedIntl = intl;
              savedNatl = natl;
            },
          ),
        ),
      ),
    );

    await tester.pumpAndSettle();

    // Select Tarifas section in SettingsSplitView
    await tester.tap(find.text('Tarifas').first);
    await tester.pumpAndSettle();

    // Tap "Editar Tarifas"
    await tester.tap(find.text('Editar Tarifas'));
    await tester.pumpAndSettle();

    expect(find.text('Configurar Tarifas'), findsOneWidget);

    // Tap Guardar and assert it dismisses without navigator assertion error
    await tester.tap(find.text('Guardar'));
    await tester.pumpAndSettle();

    expect(savedIntl, equals(12.5));
    expect(savedNatl, equals(2.5));
    expect(find.text('Configurar Tarifas'), findsNothing);

    addTearDown(tester.view.resetPhysicalSize);
    addTearDown(tester.view.resetDevicePixelRatio);
    debugDefaultTargetPlatformOverride = null;
  });

  testWidgets('SettingsScreen at narrow width (< 720) renders single SettingsList and handles theme dialog', (WidgetTester tester) async {
    debugDefaultTargetPlatformOverride = TargetPlatform.macOS;

    tester.view.physicalSize = const Size(500, 800);
    tester.view.devicePixelRatio = 1.0;

    int selectedTheme = -1;

    await tester.pumpWidget(
      MaterialApp(
        home: Scaffold(
          body: SettingsScreen(
            uiState: const UiState(
              rateInternational: 12.5,
              rateNational: 2.5,
              themeMode: 0,
            ),
            onDeveloperModeChanged: (_) {},
            onThemeModeChanged: (mode) {
              selectedTheme = mode;
            },
            onRatesChanged: (_, __) {},
          ),
        ),
      ),
    );

    await tester.pumpAndSettle();

    await tester.tap(find.text('Tema'));
    await tester.pumpAndSettle();

    expect(find.text('Seleccionar Tema'), findsOneWidget);

    await tester.tap(find.text('Claro'));
    await tester.pumpAndSettle();

    expect(selectedTheme, equals(1));
    expect(find.text('Seleccionar Tema'), findsNothing);

    addTearDown(tester.view.resetPhysicalSize);
    addTearDown(tester.view.resetDevicePixelRatio);
    debugDefaultTargetPlatformOverride = null;
  });
}
