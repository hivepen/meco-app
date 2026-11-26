import 'package:flutter/foundation.dart';
import 'package:liquid_glass_widgets/liquid_glass_widgets.dart';
import 'package:macos_ui/macos_ui.dart';
import 'package:material_ui/material_ui.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:meco/state/nauta_view_model.dart';
import 'package:meco/ui/accounts_screen.dart';
import 'package:meco/ui/app_icons.dart';

void main() {
  testWidgets('AccountsScreen shows top Liquid Glass icon button on macOS and calls onAddAccount', (WidgetTester tester) async {
    debugDefaultTargetPlatformOverride = TargetPlatform.macOS;
    bool addCalled = false;

    await tester.pumpWidget(
      MacosTheme(
        data: MacosThemeData(brightness: Brightness.light),
        child: MaterialApp(
          home: Scaffold(
            body: AccountsScreen(
              uiState: const UiState(),
              accounts: const [],
              onConnect: (_) {},
              onDisconnect: () {},
              onDeleteAccount: (_) {},
              onEditAccount: (_) {},
              onClearError: () {},
              onAddAccount: () {
                addCalled = true;
              },
            ),
          ),
        ),
      ),
    );

    await tester.pumpAndSettle();

    expect(find.text('Mis Cuentas'), findsOneWidget);
    expect(find.byType(GlassIconButton), findsOneWidget);
    expect(find.byIcon(AppIcons.add), findsOneWidget);

    await tester.tap(find.byType(GlassIconButton));
    await tester.pumpAndSettle();

    expect(addCalled, isTrue);

    debugDefaultTargetPlatformOverride = null;
  });

  testWidgets('AccountsScreen hides top button on Android', (WidgetTester tester) async {
    debugDefaultTargetPlatformOverride = TargetPlatform.android;

    await tester.pumpWidget(
      MaterialApp(
        home: Scaffold(
          body: AccountsScreen(
            uiState: const UiState(),
            accounts: const [],
            onConnect: (_) {},
            onDisconnect: () {},
            onDeleteAccount: (_) {},
            onEditAccount: (_) {},
            onClearError: () {},
            onAddAccount: () {},
          ),
        ),
      ),
    );

    await tester.pumpAndSettle();

    expect(find.text('Mis Cuentas'), findsOneWidget);
    expect(find.byType(GlassIconButton), findsNothing);

    debugDefaultTargetPlatformOverride = null;
  });
}
