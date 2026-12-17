import 'package:couch_flutter/src/audit.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  test('only production and transitive dependencies are inspected', () {
    expect(
      runtimePackages('app', [
        {
          'name': 'app',
          'dependencies': ['audio'],
          'devDependencies': ['test'],
        },
        {
          'name': 'audio',
          'dependencies': ['native'],
        },
        {'name': 'native', 'dependencies': <String>[]},
        {'name': 'test', 'dependencies': <String>[]},
      ]),
      {'app', 'audio', 'native'},
    );
  });
  test('tvOS-only port and iOS-only original stay visible', () {
    expect(
      audit({
        'audio': {'ios', 'android'},
        'audio_tvos': {'tvos'},
        'utils': {'ios', 'tvos'},
      }),
      {
        'tvos': ['audio_tvos', 'utils'],
        'iosWithoutTvos': ['audio'],
        'android': ['audio'],
      },
    );
  });
}
