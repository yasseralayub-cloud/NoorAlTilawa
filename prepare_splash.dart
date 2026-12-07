import 'dart:io';
import 'dart:ui' as ui;
import 'package:flutter/widgets.dart';
import 'package:flutter_svg/flutter_svg.dart';

const sizes = {
  'mdpi': [288, 153, 112],
  'hdpi': [432, 230, 168],
  'xhdpi': [576, 306, 224],
  'xxhdpi': [864, 459, 336],
  'xxxhdpi': [1152, 612, 448],
};

Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized();

  final source = File('assets/brand/tibyan_logo.svg');
  final root = Directory('android/app/src/main/res');
  final output = Directory('noor_splash_preview');
  if (output.existsSync()) output.deleteSync(recursive: true);
  output.createSync(recursive: true);

  for (final file in root.listSync(recursive: true).whereType<File>()) {
    final name = file.uri.pathSegments.last;
    if (name != 'launch_logo.png' && name != 'android12_splash.png') continue;

    final folder = file.parent.uri.pathSegments
        .where((s) => s.startsWith('drawable-')).last;
    final density = folder.split('-').last;
    final dims = sizes[density];
    if (dims == null) continue;

    final isNight = folder.contains('night');
    var svg = source.readAsStringSync();
    if (isNight) svg = svg.replaceAll('#000000', '#FFFFFF');

    final picture = await vg.loadPicture(SvgStringLoader(svg), null);
    final w = name == 'launch_logo.png' ? dims[1] : dims[0];
    final h = name == 'launch_logo.png' ? dims[2] : dims[0];

    final recorder = ui.PictureRecorder();
    final canvas = ui.Canvas(recorder);
    final fit = name == 'launch_logo.png' ? 0.88 : 0.78;
    final scale = (w / picture.size.width < h / picture.size.height
        ? w / picture.size.width
        : h / picture.size.height) * fit;

    canvas.translate(w / 2, h / 2);
    canvas.scale(scale);
    canvas.translate(-picture.size.width / 2, -picture.size.height / 2);
    canvas.drawPicture(picture.picture);

    final image = await recorder.endRecording().toImage(w, h);
    final bytes = await image.toByteData(format: ui.ImageByteFormat.png);

    final relative = file.path.substring(root.path.length + 1);
    final destination = File('${output.path}\\$relative');
    destination.parent.createSync(recursive: true);
    destination.writeAsBytesSync(bytes!.buffer.asUint8List());

    print('$relative  ${w}x$h  ${isNight ? "أبيض" : "أسود"}');

    picture.picture.dispose();
    image.dispose();
  }

  print('اكتمل تجهيز النسخ التجريبية دون تعديل الصور الأصلية.');
}
