Set<String> runtimePackages(String root, List<dynamic> graph) {
  final deps = {
    for (final p in graph)
      p['name'] as String: (p['dependencies'] as List).cast<String>(),
  };
  final pending = [root];
  final seen = <String>{};
  while (pending.isNotEmpty) {
    final name = pending.removeLast();
    if (seen.add(name)) {
      pending.addAll(
        deps[name] ?? (throw FormatException('Missing package $name')),
      );
    }
  }
  return seen;
}

Map<String, List<String>> audit(Map<String, Set<String>> plugins) {
  List<String> matching(bool Function(Set<String>) predicate) =>
      (plugins.keys.where((key) => predicate(plugins[key]!)).toList()..sort());
  return {
    'tvos': matching((p) => p.contains('tvos')),
    'iosWithoutTvos': matching((p) => p.contains('ios') && !p.contains('tvos')),
    'android': matching((p) => p.contains('android')),
  };
}
