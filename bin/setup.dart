import 'dart:io';
import 'package:yaml/yaml.dart';

/// Generates runners in a staging area. Never edits a phone app's manifest.
Future<void> main(List<String> args) async {
  if (args.isEmpty ||
      args.length > 2 ||
      (args.length == 2 && args.last != '--android-only') ||
      !RegExp(r'^[a-z][a-z0-9]*(\.[a-z][a-z0-9]*)+$').hasMatch(args.first)) {
    stderr.writeln(
      'Usage: dart run couch_flutter:setup org.example [--android-only]',
    );
    exitCode = 64;
    return;
  }
  final androidOnly = args.length == 2;
  final names = ['android', if (!androidOnly) 'tvos'];
  for (final name in names) {
    if (FileSystemEntity.typeSync(name, followLinks: false) !=
        FileSystemEntityType.notFound) {
      stderr.writeln(
        'Refusing to overwrite $name. Run in a separate TV app directory.',
      );
      exitCode = 73;
      return;
    }
  }
  final name =
      loadYaml(File('pubspec.yaml').readAsStringSync())['name'] as String;
  final temp = Directory.current.createTempSync('.couch_flutter_');
  try {
    final tool = androidOnly ? 'flutter' : 'flutter-tvos';
    final runner = await Process.start(tool, [
      'create',
      '--no-pub',
      '--platforms',
      'android',
      '--org',
      args.first,
      '--project-name',
      name,
      temp.path,
    ], mode: ProcessStartMode.inheritStdio);
    exitCode = await runner.exitCode;
    if (exitCode != 0) return;
    final manifest = File(
      '${temp.path}/android/app/src/main/AndroidManifest.xml',
    );
    final xml = manifest.readAsStringSync();
    if (!xml.contains('<application') ||
        !xml.contains('android.intent.category.LAUNCHER')) {
      throw const FormatException('Unknown Flutter Android manifest format.');
    }
    manifest.writeAsStringSync(
      xml
          .replaceFirst(
            '<application',
            '''
    <uses-feature android:name="android.software.leanback" android:required="true" />
    <uses-feature android:name="android.hardware.touchscreen" android:required="false" />
    <uses-permission android:name="android.permission.INTERNET" />
    <application'''
                .trimLeft(),
          )
          .replaceFirst(
            'android.intent.category.LAUNCHER',
            'android.intent.category.LEANBACK_LAUNCHER',
          )
          .replaceFirst(
            '<activity',
            '<activity android:screenOrientation="landscape"',
          ),
    );
    final dirs = [for (final n in names) Directory('${temp.path}/$n')];
    if (dirs.any((d) => !d.existsSync())) {
      throw StateError('Missing generated target');
    }
    for (final (i, dir) in dirs.indexed) {
      dir.renameSync(names[i]);
    }
    stdout.writeln(
      'TV runners ready. Add your own launcher artwork before release.',
    );
  } on ProcessException catch (e) {
    stderr.writeln('Could not start ${e.executable}. Check your PATH.');
    exitCode = 69;
  } finally {
    temp.deleteSync(recursive: true);
  }
}
