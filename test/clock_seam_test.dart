// lib/ must not read the wall clock directly.
//
// A frame drawn from DateTime.now() is a picture of the day the capture ran, so
// a golden taken today fails tomorrow and a re-shoot that changes nothing looks
// like a change. studyplanner had 28 of these across 10 files on 23 December - the store layer, the signature sheet and the record editor - so a frame drawn on one day and a frame drawn on another were pictures of two different apps.
//
// The fix is package:clock: lib reads clock.now(), and a test pins the instant
// with withClock(Clock.fixed(...)). That is why this guard has no exemption: the
// seam is the package, so the string below appears nowhere in lib/.
import 'dart:io';

import 'package:flutter_test/flutter_test.dart';

void main() {
  test('no direct wall-clock read under lib/', () {
    final offenders = <String>[];
    final lib = Directory('lib');
    expect(lib.existsSync(), isTrue,
        reason: 'run this from the repository root, where lib/ lives');
    for (final entity in lib.listSync(recursive: true)) {
      if (entity is! File || !entity.path.endsWith('.dart')) continue;
      final lines = entity.readAsLinesSync();
      for (var i = 0; i < lines.length; i++) {
        final line = lines[i];
        final code = line.trimLeft();
        if (code.startsWith('//')) continue;
        if (line.contains('DateTime.now')) {
          offenders.add('${entity.path}:${i + 1}  ${line.trim()}');
        }
      }
    }
    expect(offenders, isEmpty,
        reason: 'a picture drawn from DateTime.now() changes with the day. Read '
            'the date through package:clock - clock.now() in lib, withClock in '
            'the shot test that pins the instant:\n${offenders.join('\n')}');
  });
}
