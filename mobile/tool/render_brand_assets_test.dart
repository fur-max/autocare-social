// Renders the in-code AppLogo to launcher icon PNGs for Android and iOS.
//   flutter test tool/render_brand_assets_test.dart
import 'dart:io';
import 'dart:ui' as ui;

import 'package:autocare_social/core/widgets/brand.dart';
import 'package:flutter/rendering.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';

Future<void> _render(WidgetTester tester, int px, String path) async {
  final key = GlobalKey();
  final logical = px.toDouble();
  await tester.pumpWidget(Directionality(
    textDirection: TextDirection.ltr,
    child: Center(
      child: RepaintBoundary(
        key: key,
        child: Container(
          width: logical,
          height: logical,
          color: const Color(0xFF0B0F14),
          padding: EdgeInsets.all(logical * 0.2),
          child: AppLogo(size: logical * 0.6, color: const Color(0xFFF8FAFC), accent: const Color(0xFF3B82F6)),
        ),
      ),
    ),
  ));
  await tester.runAsync(() async {
    final boundary = key.currentContext!.findRenderObject()! as RenderRepaintBoundary;
    final image = await boundary.toImage(pixelRatio: 1);
    final bytes = await image.toByteData(format: ui.ImageByteFormat.png);
    File(path)
      ..createSync(recursive: true)
      ..writeAsBytesSync(bytes!.buffer.asUint8List());
  });
}

void main() {
  testWidgets('render launcher icons', (tester) async {
    tester.view.physicalSize = const Size(1200, 1200);
    tester.view.devicePixelRatio = 1;
    const android = {'mdpi': 48, 'hdpi': 72, 'xhdpi': 96, 'xxhdpi': 144, 'xxxhdpi': 192};
    for (final e in android.entries) {
      await _render(tester, e.value, 'android/app/src/main/res/mipmap-${e.key}/ic_launcher.png');
    }
    final iosDir = Directory('ios/Runner/Assets.xcassets/AppIcon.appiconset');
    if (iosDir.existsSync()) {
      for (final f in iosDir.listSync().whereType<File>().where((f) => f.path.endsWith('.png'))) {
        final m = RegExp(r'(\d+(?:\.\d+)?)x\d+(?:\.\d+)?@(\d)x').firstMatch(f.uri.pathSegments.last);
        final px = m == null ? 1024 : (double.parse(m.group(1)!) * int.parse(m.group(2)!)).round();
        await _render(tester, px, f.path);
      }
    }
    await _render(tester, 512, 'assets/images/app_icon.png');
  });
}
