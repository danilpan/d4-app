import 'dart:typed_data';

import 'package:flutter_test/flutter_test.dart';
import 'package:image/image.dart' as img;

import 'package:d4_app/ble/photo_codec.dart';

void main() {
  test('crc32 matches the standard check value', () {
    expect(crc32(Uint8List.fromList('123456789'.codeUnits)), 0xCBF43926);
  });

  test('encodePhoto: size, rgb565 little-endian, circular black mask', () {
    final src = img.Image(width: 800, height: 600);
    img.fill(src, color: img.ColorRgb8(255, 255, 255));
    final out = encodePhoto(Uint8List.fromList(img.encodePng(src)));
    expect(out.length, photoBytes);
    int px(int x, int y) {
      final i = (y * photoSide + x) * 2;
      return out[i] | (out[i + 1] << 8);
    }

    expect(px(233, 233), 0xFFFF); // центр - белый
    expect(px(0, 0), 0); // угол вне круга - чёрный
    expect(px(465, 465), 0);
  });

  test('encodePhoto rejects garbage', () {
    expect(() => encodePhoto(Uint8List.fromList([1, 2, 3])), throwsFormatException);
  });
}
