import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:get/get.dart';

import 'package:ulasbuku/main.dart';

void main() {
  tearDown(() {
    Get.reset();
  });

  testWidgets('Splash screen renders UlasBuku title and skip reveals actions',
      (WidgetTester tester) async {
    await tester.pumpWidget(const UlasBukuApp());

    expect(find.text('UlasBuku'), findsOneWidget);

    // Tap to skip splash choreography to final stage
    await tester.tap(find.byType(GestureDetector).first);
    await tester.pumpAndSettle();

    expect(find.text('Daftar Akun Baru'), findsOneWidget);
    expect(find.text('Masuk ke Akun'), findsOneWidget);
  });
}
