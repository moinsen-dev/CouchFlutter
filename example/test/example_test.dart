import 'package:couch_flutter_example/main.dart' as demo;
import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  testWidgets(
    'standalone example changes the selection and handles system back',
    (tester) async {
      demo.main();
      await tester.pumpAndSettle();
      expect(find.text('Choose a city'), findsOneWidget);
      await tester.sendKeyEvent(LogicalKeyboardKey.arrowRight);
      await tester.pumpAndSettle();
      await tester.sendKeyEvent(LogicalKeyboardKey.enter);
      await tester.pumpAndSettle();
      expect(find.text('Porto  ·  Playing'), findsOneWidget);
      await tester.binding.handlePopRoute();
      await tester.pumpAndSettle();
      expect(find.text('Choose a city'), findsOneWidget);
    },
  );
}
