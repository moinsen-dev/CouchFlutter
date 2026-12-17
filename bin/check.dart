import 'dart:convert';
import 'dart:io';
import 'package:yaml/yaml.dart';
import 'package:couch_flutter/src/audit.dart';

void main(List<String> args) {
  if (args.where((a) => !a.startsWith('--')).length > 1 ||
      args.any(
        (a) => a.startsWith('--') && !['--json', '--strict'].contains(a),
      )) {
    stderr.writeln(
      'Usage: dart run couch_flutter:check [directory] [--json] [--strict]',
    );
    exitCode = 64;
    return;
  }
  final root = Directory(
    args.where((a) => !a.startsWith('--')).firstOrNull ?? '.',
  );
  try {
    final report = inspect(root);
    if (args.contains('--json')) {
      stdout.writeln(jsonEncode(report));
    } else {
      stdout.writeln('Native plugin declarations (runtime dependencies only)');
      for (final entry in report.entries) {
        stdout.writeln('${entry.key}: ${entry.value.join(', ')}');
      }
      stdout.writeln(
        'Check missing ports manually. Separate platform packages may cover them.',
      );
    }
    if (args.contains('--strict') && report['iosWithoutTvos']!.isNotEmpty) {
      exitCode = 1;
    }
  } on Object catch (e) {
    stderr.writeln('Cannot read this app. Run flutter pub get first. $e');
    exitCode = 65;
  }
}

Map<String, List<String>> inspect(Directory root) {
  final config = File.fromUri(
    root.absolute.uri.resolve('.dart_tool/package_config.json'),
  );
  final graph = jsonDecode(
    File.fromUri(config.uri.resolve('package_graph.json')).readAsStringSync(),
  );
  final packages = jsonDecode(config.readAsStringSync())['packages'] as List;
  final app = loadYaml(
    File.fromUri(root.absolute.uri.resolve('pubspec.yaml')).readAsStringSync(),
  )['name'];
  final names = runtimePackages(app, graph['packages']);
  final plugins = <String, Set<String>>{};
  for (final p in packages) {
    final name = p['name'] as String;
    if (!names.contains(name)) continue;
    final path = Directory.fromUri(
      config.uri.resolve(p['rootUri']),
    ).absolute.uri;
    final spec = loadYaml(
      File.fromUri(path.resolve('pubspec.yaml')).readAsStringSync(),
    );
    final platforms = spec['flutter']?['plugin']?['platforms'];
    if (platforms is Map) {
      plugins[name] = {
        for (final entry in platforms.entries)
          if (entry.value is Map && !entry.value.containsKey('default_package'))
            entry.key as String,
      };
    }
  }
  if (!packages.any((p) => p['name'] == app)) {
    throw FormatException('Unknown app $app');
  }
  return audit(plugins);
}
