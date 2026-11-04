// This is a basic Flutter widget test.
//
// To perform an interaction with a widget in your test, use the WidgetTester
// utility in the flutter_test package. For example, you can send tap and scroll
// gestures. You can also use WidgetTester to find child widgets in the widget
// tree, read text, and verify that the values of widget properties are correct.

import 'package:flutter_test/flutter_test.dart';
import 'package:meco/main.dart';
import 'package:meco/state/nauta_view_model.dart';

void main() {
  testWidgets('App initialization test', (WidgetTester tester) async {
    final viewModel = NautaViewModel();
    await tester.pumpWidget(MecoRootApp(viewModel: viewModel));
    expect(find.text('Meco'), findsWidgets);
  });
}
