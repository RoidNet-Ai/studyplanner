import 'dart:convert';

import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:shared_preferences/shared_preferences.dart';

import 'package:studyplanner/app.dart';
import 'package:studyplanner/data/store.dart';

Future<void> _loadFonts() async {
  final en = FontLoader('Noto Sans')
    ..addFont(rootBundle.load('assets/fonts/noto/NotoSans-Regular.ttf'))
    ..addFont(rootBundle.load('assets/fonts/noto/NotoSans-Bold.ttf'));
  await en.load();
  final ar = FontLoader('Almarai')
    ..addFont(rootBundle.load('assets/fonts/almarai/Almarai-Regular.ttf'))
    ..addFont(rootBundle.load('assets/fonts/almarai/Almarai-Bold.ttf'));
  await ar.load();
  final icons = FontLoader('MaterialIcons')
    ..addFont(rootBundle.load('fonts/MaterialIcons-Regular.otf'));
  await icons.load();
}

const _seed = [
  {
    "id": "1",
    "topic": "Cell division and mitosis",
    "subject": "Biology",
    "hours": 1.5,
    "session": "2026-12-19",
    "priority": "high",
    "done": false,
    "notes": "Chapter 4, diagram practice"
  },
  {
    "id": "2",
    "topic": "Quadratic equations",
    "subject": "Maths",
    "hours": 1.0,
    "session": "2026-12-19",
    "priority": "high",
    "done": true,
    "notes": "Past paper Q7 to Q12"
  },
  {
    "id": "3",
    "topic": "Cold War timelines",
    "subject": "History",
    "hours": 1.0,
    "session": "2026-12-20",
    "priority": "medium",
    "done": false,
    "notes": ""
  },
  {
    "id": "4",
    "topic": "Arabic essay draft",
    "subject": "Arabic",
    "hours": 0.75,
    "session": "2026-12-21",
    "priority": "low",
    "done": false,
    "notes": "Outline only"
  },
  {
    "id": "5",
    "topic": "Organic chemistry reactions",
    "subject": "Chemistry",
    "hours": 2.0,
    "session": "2026-12-22",
    "priority": "high",
    "done": false,
    "notes": ""
  }
];

void main() {
  testWidgets('home screen with the signature surface', (tester) async {
    debugDisableShadows = false;
    await _loadFonts();
    SharedPreferences.setMockInitialValues({'records': jsonEncode(_seed)});
    final controller = await AppController.load();
    tester.view.physicalSize = const Size(1170, 4800);
    tester.view.devicePixelRatio = 3.0;
    addTearDown(tester.view.resetPhysicalSize);
    addTearDown(tester.view.resetDevicePixelRatio);
    await tester.pumpWidget(RoidApp(controller: controller));
    await tester.pump(const Duration(milliseconds: 400));
    await expectLater(find.byType(MaterialApp), matchesGoldenFile('goldens/signature.png'));
    await tester.tap(find.text('Settings').last);
    await tester.pumpAndSettle(const Duration(milliseconds: 100));
    await expectLater(find.byType(MaterialApp), matchesGoldenFile('goldens/export.png'));
    debugDisableShadows = true;
  });
}
