import 'dart:io';
import 'dart:ui' as ui;
import 'package:flutter/widgets.dart';
import 'package:flutter_svg/flutter_svg.dart';

Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized();

  final svg = File('assets/brand/tibyan_logo.svg').readAsStringSync();
  final picture = await vg.loadPicture(SvgStringLoader(svg), null);

  final recorder = ui.PictureRecorder();
  final canvas = ui.Canvas(recorder);
  canvas.drawPicture(picture.picture);

  final image = await recorder.endRecording().toImage(1024, 544);
  final bytes = await image.toByteData(format: ui.ImageByteFormat.png);

  File('noor_logo_preview.png')
      .writeAsBytesSync(bytes!.buffer.asUint8List());

  picture.picture.dispose();
  image.dispose();

  print('تم إنشاء noor_logo_preview.png');
}
