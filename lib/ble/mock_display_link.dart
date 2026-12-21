import 'dart:async';
import 'dart:convert';
import 'dart:typed_data';

import '../models/display_config.dart';
import '../models/display_status.dart';
import 'display_link.dart';
import 'photo_codec.dart';

/// Эмулятор дисплея: ничего не отправляет по радио, а печатает то, что ушло
/// бы в BLE. Нужен, пока прошивка дисплея не умеет GATT.
class MockDisplayLink implements DisplayLink {
  final _ctrl = StreamController<LinkState>.broadcast();
  LinkState _state = LinkState.disconnected;
  final List<String> log = [];

  void _set(LinkState s) {
    _state = s;
    _ctrl.add(s);
  }

  @override
  LinkState get state => _state;
  @override
  Stream<LinkState> get stateStream => _ctrl.stream;
  @override
  String? get deviceName => _state == LinkState.connected ? 'D4 Display (mock)' : null;

  @override
  Future<void> connect() async {
    _set(LinkState.scanning);
    await Future.delayed(const Duration(milliseconds: 600));
    _set(LinkState.connecting);
    await Future.delayed(const Duration(milliseconds: 400));
    _set(LinkState.connected);
  }

  @override
  Future<void> disconnect() async => _set(LinkState.disconnected);

  @override
  Future<void> sendConfig(DisplayConfig config) async {
    if (_state != LinkState.connected) throw StateError('Display not connected');
    log.add('config ${jsonEncode(config.toProtocolJson())}');
  }

  @override
  Future<void> setTime(DateTime now) async {
    if (_state != LinkState.connected) throw StateError('Display not connected');
    log.add('set_time ${now.millisecondsSinceEpoch ~/ 1000} tz=${now.timeZoneOffset.inMinutes}');
  }

  @override
  Future<void> sendPhoto(Uint8List rgb565, {void Function(double)? onProgress}) async {
    if (_state != LinkState.connected) throw StateError('Display not connected');
    const steps = 10;
    for (var i = 1; i <= steps; i++) {
      await Future.delayed(const Duration(milliseconds: 80));
      onProgress?.call(i / steps);
    }
    log.add('photo ${rgb565.length} bytes crc32=${crc32(rgb565).toRadixString(16)}');
  }

  @override
  Future<DisplayStatus> readStatus() async {
    if (_state != LinkState.connected) throw StateError('Display not connected');
    return const DisplayStatus(nodeLinked: true, nodeAgeS: 2, vbat: 13.8, phones: 1);
  }
}
