import 'dart:convert';
import 'dart:io';
import 'package:flutter_test/flutter_test.dart';
import '../bin/check.dart' as cli;

void main() {
  late Directory app;
  setUp(() {
    app = Directory.systemTemp.createTempSync('couch_test_');
  });
  tearDown(() => app.deleteSync(recursive: true));
  test('relative and absolute package roots work without a trailing slash', () {
    final native = Directory('${app.path}/native')..createSync();
    final config = Directory('${app.path}/.dart_tool')..createSync();
    File('${app.path}/pubspec.yaml').writeAsStringSync('name: demo');
    File('${native.path}/pubspec.yaml').writeAsStringSync('''
name: native
flutter:
  plugin:
    platforms:
      ios:
        pluginClass: MyPlugin
      android:
        default_package: other
''');
    File('${config.path}/package_config.json').writeAsStringSync(
      jsonEncode({
        'packages': [
          {'name': 'demo', 'rootUri': '..'},
          {'name': 'native', 'rootUri': Uri.file(native.path).toString()},
        ],
      }),
    );
    File('${config.path}/package_graph.json').writeAsStringSync(
      jsonEncode({
        'packages': [
          {
            'name': 'demo',
            'dependencies': ['native'],
          },
          {'name': 'native', 'dependencies': []},
        ],
      }),
    );
    expect(cli.inspect(app), {
      'tvos': <String>[],
      'iosWithoutTvos': ['native'],
      'android': <String>[],
    });
  });

  test(
    'setup refuses existing runners before calling any generators',
    () async {
      final folder = Directory('${app.path}/android')..createSync();
      final marker = File('${folder.path}/existing')..writeAsStringSync('keep');
      final result = await Process.run('dart', [
        '--packages=${File(".dart_tool/package_config.json").absolute.path}',
        File('bin/setup.dart').absolute.path,
        'dev.example',
        '--android-only',
      ], workingDirectory: app.path);
      expect(result.exitCode, 73, reason: result.stderr.toString());
      expect(marker.readAsStringSync(), 'keep');
    },
  );
}
