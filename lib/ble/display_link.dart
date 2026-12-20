import '../models/display_config.dart';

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
}
