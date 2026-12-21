import 'dart:typed_data';

import '../models/display_config.dart';
import '../models/display_status.dart';

enum LinkState { disconnected, scanning, connecting, connected }

/// Канал к дисплею. Реализации: [BleDisplayLink] (настоящий BLE, на стороне
/// прошивки пока не реализован) и MockDisplayLink (эмулятор для разработки).
abstract class DisplayLink {
  LinkState get state;
  Stream<LinkState> get stateStream;
  String? get deviceName;

  Future<void> connect();
  Future<void> disconnect();

  /// Записывает настройки (Config из docs/ble_protocol.md).
  Future<void> sendConfig(DisplayConfig config);

  /// Выставляет время дисплея (Command set_time).
  Future<void> setTime(DateTime now);

  /// Передаёт фото (готовый кадр RGB565 из `encodePhoto`) на страницу-фото.
  /// [onProgress] - доля 0..1. Бросает исключение, если дисплей отклонил
  /// (например, не сошёлся CRC).
  Future<void> sendPhoto(Uint8List rgb565, {void Function(double)? onProgress});

  /// Состояние цепочки (связь дисплея с OBD-узлом, напряжение АКБ, привязки).
  Future<DisplayStatus> readStatus();
}
