import 'dart:io';
import 'dart:typed_data';
import 'dart:ui';

import 'package:flutter_test/flutter_test.dart';

const _side = 1024.0;
const _ground = Color(0xFF1D2128);
const _stone = Color(0xFF2F3540);
const _gold = Color(0xFFDCAE3F);

Path _cutCorners(Rect rect, double cut) => Path()
  ..addPolygon([
    rect.topLeft + Offset(cut, 0),
    rect.topRight + Offset(-cut, 0),
    rect.topRight + Offset(0, cut),
    rect.bottomRight + Offset(0, -cut),
    rect.bottomRight + Offset(-cut, 0),
    rect.bottomLeft + Offset(cut, 0),
    rect.bottomLeft + Offset(0, -cut),
    rect.topLeft + Offset(0, cut),
  ], true);

void _draw(Canvas canvas, {required double inset}) {
  final body = const Rect.fromLTWH(0, 0, _side, _side).deflate(inset);
  final radius = Radius.circular(body.width * 0.225);
  final stone = Rect.fromCenter(
    center: body.center,
    width: body.width * 0.72,
    height: body.width * 0.72,
  );
  final unit = stone.width / 32;
  final gold = Paint()..color = _gold;
  canvas
    ..drawRRect(RRect.fromRectAndRadius(body, radius), Paint()..color = _ground)
    ..drawPath(_cutCorners(stone, unit * 9), Paint()..color = _stone)
    ..drawLine(
      stone.center - Offset(unit * 8, 0),
      stone.center + Offset(unit * 8, 0),
      gold
        ..strokeWidth = unit * 3.4
        ..strokeCap = StrokeCap.round,
    )
    ..drawCircle(stone.center - Offset(0, unit * 6.9), unit * 2.6, gold)
    ..drawCircle(stone.center + Offset(0, unit * 6.9), unit * 2.6, gold);
}

Future<Uint8List> _pngOf(int size, {required double inset}) async {
  final recorder = PictureRecorder();
  final canvas = Canvas(recorder)..scale(size / _side);
  _draw(canvas, inset: inset);
  final image = await recorder.endRecording().toImage(size, size);
  return (await image.toByteData(format: ImageByteFormat.png))!.buffer.asUint8List();
}

Uint8List _icoOf(Map<int, Uint8List> images) {
  final header = BytesBuilder();
  final body = BytesBuilder();
  Uint8List short(int value) =>
      Uint8List(2)..buffer.asByteData().setUint16(0, value, Endian.little);
  Uint8List long(int value) => Uint8List(4)..buffer.asByteData().setUint32(0, value, Endian.little);
  header
    ..add(short(0))
    ..add(short(1))
    ..add(short(images.length));
  var offset = 6 + 16 * images.length;
  for (final MapEntry(key: size, value: png) in images.entries) {
    header
      ..add([size % 256, size % 256, 0, 0])
      ..add(short(1))
      ..add(short(32))
      ..add(long(png.length))
      ..add(long(offset));
    body.add(png);
    offset += png.length;
  }
  return (header..add(body.takeBytes())).takeBytes();
}

void main() {
  test('draws the icons', () async {
    const mac = 'macos/Runner/Assets.xcassets/AppIcon.appiconset';
    for (final size in [16, 32, 64, 128, 256, 512, 1024]) {
      File('$mac/app_icon_$size.png').writeAsBytesSync(await _pngOf(size, inset: 100));
    }
    File('windows/runner/resources/app_icon.ico').writeAsBytesSync(
      _icoOf({
        for (final size in [16, 32, 48, 64, 128, 256]) size: await _pngOf(size, inset: 24),
      }),
    );
    Directory('packaging').createSync(recursive: true);
    for (final size in [128, 512]) {
      File('packaging/obelus-$size.png').writeAsBytesSync(await _pngOf(size, inset: 24));
    }
  });
}
