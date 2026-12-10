// Run: flutter test tools/branding_assets_test.dart
import 'dart:io';
import 'dart:ui' as ui;
import 'package:flutter_test/flutter_test.dart';

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();
  test('render launcher vector at Android density sizes', () async {
    for (final entry in {
      'mdpi': 48,
      'hdpi': 72,
      'xhdpi': 96,
      'xxhdpi': 144,
      'xxxhdpi': 192,
      'preview': 512,
    }.entries) {
      final recorder = ui.PictureRecorder();
      final canvas = ui.Canvas(recorder)..scale(entry.value / 108);
      canvas.drawColor(const ui.Color(0xff000000), ui.BlendMode.src);
      final outer = ui.Path()
        ..moveTo(54, 22)
        ..cubicTo(64, 29, 73, 31, 80, 32)
        ..lineTo(80, 51)
        ..cubicTo(80, 69, 70, 79, 54, 87)
        ..cubicTo(38, 79, 28, 69, 28, 51)
        ..lineTo(28, 32)
        ..cubicTo(35, 31, 44, 29, 54, 22)
        ..close();
      canvas.drawPath(
        outer,
        ui.Paint()
          ..shader = ui.Gradient.linear(
            const ui.Offset(28, 22),
            const ui.Offset(80, 87),
            const [
              ui.Color(0xffffffff),
              ui.Color(0xffbcc7d5),
              ui.Color(0xfff8faff),
              ui.Color(0xff77869b),
            ],
            [0, 0.35, 0.52, 1],
          ),
      );
      final rim = ui.Path()
        ..moveTo(54, 27)
        ..cubicTo(63, 33, 71, 35, 76, 36)
        ..lineTo(76, 51)
        ..cubicTo(76, 66, 68, 75, 54, 82)
        ..cubicTo(40, 75, 32, 66, 32, 51)
        ..lineTo(32, 36)
        ..cubicTo(37, 35, 45, 33, 54, 27)
        ..close();
      canvas.drawPath(rim, ui.Paint()..color = const ui.Color(0xff344256));
      final inner = ui.Path()
        ..moveTo(54, 29)
        ..cubicTo(62, 34, 69, 36, 74, 37)
        ..lineTo(74, 51)
        ..cubicTo(74, 65, 67, 73, 54, 80)
        ..cubicTo(41, 73, 34, 65, 34, 51)
        ..lineTo(34, 37)
        ..cubicTo(39, 36, 46, 34, 54, 29)
        ..close();
      canvas.drawPath(
        inner,
        ui.Paint()
          ..shader = ui.Gradient.linear(
            const ui.Offset(34, 29),
            const ui.Offset(74, 80),
            const [ui.Color(0xffffffff), ui.Color(0xff9aa9bd)],
          ),
      );
      final letter = ui.Path()
        ..moveTo(44, 39)
        ..lineTo(67, 39)
        ..lineTo(67, 46)
        ..lineTo(52, 46)
        ..lineTo(52, 52)
        ..lineTo(64, 52)
        ..lineTo(64, 59)
        ..lineTo(52, 59)
        ..lineTo(52, 71)
        ..lineTo(44, 71)
        ..close();
      canvas.drawPath(letter, ui.Paint()..color = const ui.Color(0xff0865e8));
      final picture = recorder.endRecording();
      final image = await picture.toImage(entry.value, entry.value);
      final bytes = await image.toByteData(format: ui.ImageByteFormat.png);
      final path = entry.key == 'preview'
          ? 'assets/images/familyshield_icon.png'
          : 'android/app/src/main/res/mipmap-${entry.key}/ic_launcher.png';
      await File(path).writeAsBytes(bytes!.buffer.asUint8List());
      image.dispose();
      picture.dispose();
    }
  });
}
