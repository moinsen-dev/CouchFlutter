import 'package:couch_flutter/couch_flutter.dart';
import 'package:flutter/widgets.dart';

void main() => runApp(
  WidgetsApp(
    debugShowCheckedModeBanner: false,
    color: const Color(0xff09152b),
    home: const ListeningRoom(),
    pageRouteBuilder: <T>(settings, builder) => PageRouteBuilder<T>(
      settings: settings,
      pageBuilder: (context, _, _) => builder(context),
    ),
  ),
);

class ListeningRoom extends StatefulWidget {
  const ListeningRoom({super.key});
  @override
  State<ListeningRoom> createState() => _ListeningRoomState();
}

class _ListeningRoomState extends State<ListeningRoom> {
  static const titles = [
    'Bergen',
    'Porto',
    'Oslo',
    'Kyoto',
    'Helsinki',
    'Lisbon',
  ];
  static const colors = [
    0xff2b5266,
    0xff884834,
    0xff435283,
    0xff714261,
    0xff225851,
    0xff764923,
  ];
  int? selected;
  bool playing = false;
  void toggle() => setState(() {
    selected ??= 0;
    playing = !playing;
  });
  @override
  Widget build(BuildContext context) => ColoredBox(
    color: const Color(0xff09152b),
    child: DefaultTextStyle(
      style: const TextStyle(color: Color(0xfffafafa), fontSize: 25),
      child: CouchScreen(
        onPlayPause: toggle,
        onBack: selected == null
            ? null
            : () => setState(() {
                selected = null;
                playing = false;
              }),
        child: CouchCanvas(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              const Text(
                'COUCHFLUTTER    /    REMOTE DEMO',
                style: TextStyle(
                  color: Color(0xffffbd59),
                  fontSize: 17,
                  letterSpacing: 2,
                ),
              ),
              const SizedBox(height: 18),
              Text(
                selected == null
                    ? 'Choose a city'
                    : '${titles[selected!]}  ·  ${playing ? "Playing" : "Paused"}',
                style: const TextStyle(
                  fontWeight: FontWeight.bold,
                  fontSize: 46,
                ),
              ),
              const SizedBox(height: 32),
              CouchShelf(
                children: [
                  for (final (i, title) in titles.indexed)
                    CouchButton(
                      autofocus: i == 0,
                      onPressed: () => setState(() {
                        selected = i;
                        playing = true;
                      }),
                      label: title,
                      child: ClipRRect(
                        borderRadius: BorderRadius.circular(16),
                        child: CustomPaint(
                          painter: _Postcard(i, Color(colors[i])),
                          child: SizedBox(
                            width: 247,
                            height: 282,
                            child: Padding(
                              padding: const EdgeInsets.all(21),
                              child: Column(
                                crossAxisAlignment: CrossAxisAlignment.start,
                                children: [
                                  Text(
                                    '0${i + 1}',
                                    style: const TextStyle(
                                      fontSize: 18,
                                      letterSpacing: 2,
                                    ),
                                  ),
                                  const Spacer(),
                                  Text(
                                    title,
                                    style: const TextStyle(
                                      fontSize: 31,
                                      fontWeight: FontWeight.w700,
                                    ),
                                  ),
                                ],
                              ),
                            ),
                          ),
                        ),
                      ),
                    ),
                ],
              ),
              const SizedBox(height: 32),
              const Text(
                'Arrows to move    /    Select to choose    /    Back to clear',
                style: TextStyle(color: Color(0xffb3c9df), fontSize: 20),
              ),
            ],
          ),
        ),
      ),
    ),
  );
}

class _Postcard extends CustomPainter {
  const _Postcard(this.index, this.color);
  final int index;
  final Color color;
  @override
  void paint(Canvas canvas, Size size) {
    final rect = Offset.zero & size;
    final sky = LinearGradient(
      begin: Alignment.topCenter,
      end: Alignment.bottomCenter,
      colors: [color, Color.lerp(color, const Color(0xffffd6aa), .84)!],
    );
    canvas.drawRect(rect, Paint()..shader = sky.createShader(rect));
    final sun = Offset(
      65 + (index * 83 + 84) % 118.0,
      66 + (index * 31) % 43.0,
    );
    canvas.drawCircle(sun, 29, Paint()..color = const Color(0xffffdf9b));
    final horizon = size.height * .58;
    for (var layer = 0; layer < 3; layer++) {
      final ridge = Path()..moveTo(0, horizon);
      for (var x = 0; x <= 270; x += 30) {
        final h = ((x ~/ 30 + index) * ((layer + 1) * 23 + index * 7)) % 57;
        ridge.lineTo(x.toDouble(), horizon - 18 - h * .86 + layer * 9);
      }
      ridge.lineTo(270, horizon);
      canvas.drawPath(
        ridge,
        Paint()
          ..color = Color.lerp(color, const Color(0xff0a1934), layer * .41)!,
      );
    }
    canvas.drawRect(
      Rect.fromLTWH(0, horizon, size.width, size.height - horizon),
      Paint()
        ..shader =
            LinearGradient(
              begin: Alignment.topCenter,
              end: Alignment.bottomCenter,
              colors: [color, const Color(0xff0a152a)],
            ).createShader(
              Rect.fromLTWH(0, horizon, size.width, size.height - horizon),
            ),
    );
    for (var i = 0; i < 10; i++) {
      final o = Offset(sun.dx + (i * 19) % 17 - 8, horizon + i * 4 + 2);
      final w = Offset(25 - i * 2.0, 0);
      canvas.drawLine(
        o - w,
        o + w,
        Paint()
          ..color = const Color(0x99ffdf9b)
          ..strokeWidth = 1.6,
      );
    }
  }

  @override
  bool shouldRepaint(_Postcard old) => old.index != index || old.color != color;
}
