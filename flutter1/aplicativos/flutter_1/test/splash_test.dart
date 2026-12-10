import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:familyshield/ui/design.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:familyshield/ui/splash_screen.dart';

void main() {
  testWidgets('splash piano black e marca Digital Protect', (tester) async {
    tester.view.physicalSize = const Size(390, 844);
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.resetPhysicalSize);
    addTearDown(tester.view.resetDevicePixelRatio);
    await (FontLoader(
      'Inter',
    )..addFont(rootBundle.load('assets/fonts/Inter.ttf'))).load();
    await tester.pumpWidget(
      MaterialApp(theme: appTheme(), home: const SplashScreen()),
    );
    await tester.runAsync(() async {
      await precacheImage(
        const AssetImage('assets/images/digital_protect_splash.png'),
        tester.element(find.byType(SplashScreen)),
      );
    });
    await tester.pump();
    expect(find.text('FAMILY SHIELD'), findsOneWidget);
    expect(tester.takeException(), isNull);
    await expectLater(
      find.byType(SplashScreen),
      matchesGoldenFile('goldens/splash.png'),
    );
  });
}
