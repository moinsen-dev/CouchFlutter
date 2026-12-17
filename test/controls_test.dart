import 'package:couch_flutter/couch_flutter.dart';
import 'package:flutter/services.dart';
import 'package:flutter/widgets.dart';
import 'package:flutter_test/flutter_test.dart';

Widget app(Widget screen) =>
    WidgetsApp(color: const Color(0xff000000), builder: (_, _) => screen);

void main() {
  testWidgets(
    'remote navigation skips disabled controls, scrolls and activates once',
    (tester) async {
      var pressed = -1, count = 0;
      await tester.pumpWidget(
        app(
          CouchScreen(
            child: Center(
              child: CouchShelf(
                children: [
                  for (int i = 0; i < 5; i++)
                    CouchButton(
                      autofocus: i == 0,
                      onPressed: i == 1
                          ? null
                          : () {
                              pressed = i;
                              count++;
                            },
                      child: SizedBox(
                        width: 280,
                        height: 100,
                        child: Text('Book $i'),
                      ),
                    ),
                ],
              ),
            ),
          ),
        ),
      );
      await tester.pumpAndSettle();
      await tester.sendKeyEvent(LogicalKeyboardKey.arrowRight);
      await tester.pumpAndSettle();
      await tester.sendKeyDownEvent(LogicalKeyboardKey.enter);
      await tester.sendKeyRepeatEvent(LogicalKeyboardKey.enter);
      await tester.sendKeyUpEvent(LogicalKeyboardKey.enter);
      expect(pressed, 2);
      expect(count, 1);
      expect(
        tester.getRect(find.byType(CouchButton).at(2)).right,
        lessThanOrEqualTo(760),
      );
      await tester.sendKeyEvent(LogicalKeyboardKey.arrowRight);
      await tester.pumpAndSettle();
      await tester.sendKeyEvent(LogicalKeyboardKey.select);
      expect(pressed, 3);
      await tester.tap(find.text('Book 3'));
      expect(count, 3);
    },
  );
  testWidgets('media keys and back invoke the innermost matching command', (
    tester,
  ) async {
    final calls = <String>[];
    await tester.pumpWidget(
      app(
        CouchScreen(
          onPlayPause: () => calls.add('outer'),
          onNext: () => calls.add('next'),
          child: CouchScreen(
            onBack: () => calls.add('back'),
            onPlayPause: () => calls.add('play'),
            child: CouchButton(
              onPressed: () => calls.add('button'),
              autofocus: true,
              child: const Text('Listen'),
            ),
          ),
        ),
      ),
    );
    await tester.pumpAndSettle();
    for (final key in [
      LogicalKeyboardKey.mediaPlayPause,
      LogicalKeyboardKey.mediaTrackNext,
      LogicalKeyboardKey.goBack,
      LogicalKeyboardKey.gameButtonA,
    ]) {
      await tester.sendKeyEvent(key, physicalKey: PhysicalKeyboardKey.keyA);
    }
    expect(calls, ['play', 'next', 'back', 'button']);
  });
  testWidgets('canvas fills a 16:9 screen and respects platform safe areas', (
    tester,
  ) async {
    tester.view.devicePixelRatio = 1;
    tester.view.physicalSize = const Size(1920, 1080);
    addTearDown(tester.view.reset);
    const key = ValueKey('stage');
    await tester.pumpWidget(
      app(
        const CouchScreen(
          child: CouchCanvas(
            child: ColoredBox(key: key, color: Color(0xff112233)),
          ),
        ),
      ),
    );
    final rect = tester.getRect(find.byKey(key));
    expect(rect.left, closeTo(96, .01));
    expect(rect.top, closeTo(54, .01));
    expect(rect.width, closeTo(1728, .01));
  });
  testWidgets(
    'back via system navigation closes a temporary mode before leaving',
    (tester) async {
      var intercepted = false;
      await tester.pumpWidget(
        WidgetsApp(
          color: const Color(0xff000000),
          home: CouchScreen(
            onBack: () => intercepted = true,
            child: const Text('Blackout'),
          ),
          pageRouteBuilder: <T>(s, b) => PageRouteBuilder<T>(
            settings: s,
            pageBuilder: (context, _, _) => b(context),
          ),
        ),
      );
      await tester.pumpAndSettle();
      await tester.binding.handlePopRoute();
      await tester.pumpAndSettle();
      expect(intercepted, isTrue);
    },
  );
}
