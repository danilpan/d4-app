import 'dart:typed_data';

import 'package:image/image.dart' as img;

/// Сторона кадра дисплея, px.
const photoSide = 466;

/// Размер кадра в байтах (RGB565, 2 байта на пиксель).
const photoBytes = photoSide * photoSide * 2;

/// Превращает снимок любого формата (jpeg/png/heic, что понимает `image`) в то,
/// что ждёт дисплей: квадрат по центру, 466x466, круглая маска (вне круга -
/// чёрный: AMOLED не светится), RGB565 little-endian, как буфер LVGL.
/// Бросает [FormatException], если картинку не удалось разобрать.
Uint8List encodePhoto(Uint8List imageBytes) {
  final decoded = img.decodeImage(imageBytes);
  if (decoded == null) throw const FormatException('Unsupported image');
  final sq = img.copyResizeCropSquare(img.bakeOrientation(decoded), size: photoSide);
  final out = Uint8List(photoBytes);
  const c = (photoSide - 1) / 2;
  const r2 = (photoSide / 2) * (photoSide / 2);
  var i = 0;
  for (var y = 0; y < photoSide; y++) {
    for (var x = 0; x < photoSide; x++) {
      var v = 0;
      final dx = x - c, dy = y - c;
      if (dx * dx + dy * dy <= r2) {
        final p = sq.getPixel(x, y);
        final r = p.r.toInt(), g = p.g.toInt(), b = p.b.toInt();
        v = ((r & 0xF8) << 8) | ((g & 0xFC) << 3) | (b >> 3);
      }
      out[i++] = v & 0xFF;
      out[i++] = v >> 8;
    }
  }
  return out;
}

/// CRC-32 (zlib/IEEE) - совпадает с esp_rom_crc32_le(0, ...) на дисплее.
int crc32(Uint8List data) {
  var crc = 0xFFFFFFFF;
  for (final b in data) {
    crc ^= b;
    for (var k = 0; k < 8; k++) {
      crc = (crc & 1) != 0 ? (crc >> 1) ^ 0xEDB88320 : crc >> 1;
    }
  }
  return crc ^ 0xFFFFFFFF;
}
