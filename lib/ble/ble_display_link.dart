import 'dart:async';
import 'dart:convert';

import 'package:flutter_blue_plus/flutter_blue_plus.dart';

import '../models/display_config.dart';
import 'display_link.dart';

/// Настоящий BLE (docs/ble_protocol.md). UUID - черновик, должны совпасть с
/// прошивкой дисплея, когда там появится GATT. НЕ проверено на железе.
class BleDisplayLink implements DisplayLink {
  static const serviceUuid = 'd4d00001-5a3b-4c1e-9f00-0d4d15b1a001';
  static const configUuid = 'd4d00002-5a3b-4c1e-9f00-0d4d15b1a001';
  static const commandUuid = 'd4d00003-5a3b-4c1e-9f00-0d4d15b1a001';
  static const deviceNameInAdv = 'D4 Display';

  final _ctrl = StreamController<LinkState>.broadcast();
  LinkState _state = LinkState.disconnected;
  BluetoothDevice? _device;
  BluetoothCharacteristic? _config;
  BluetoothCharacteristic? _command;

  void _set(LinkState s) {
    _state = s;
    _ctrl.add(s);
  }

  @override
  LinkState get state => _state;
  @override
  Stream<LinkState> get stateStream => _ctrl.stream;
  @override
  String? get deviceName => _device?.platformName;

  @override
  Future<void> connect() async {
    _set(LinkState.scanning);
    try {
      await FlutterBluePlus.startScan(
        withServices: [Guid(serviceUuid)],
        timeout: const Duration(seconds: 8),
      );
      final results = await FlutterBluePlus.scanResults
          .firstWhere((r) => r.isNotEmpty)
          .timeout(const Duration(seconds: 8));
      await FlutterBluePlus.stopScan();
      _set(LinkState.connecting);
      final device = results.first.device;
      await device.connect(license: License.free);
      final services = await device.discoverServices();
      final svc = services.firstWhere((s) => s.uuid == Guid(serviceUuid));
      _config = svc.characteristics.firstWhere((c) => c.uuid == Guid(configUuid));
      _command = svc.characteristics.firstWhere((c) => c.uuid == Guid(commandUuid));
      _device = device;
      // Чтение защищённой характеристики сразу запускает привязку (iOS покажет
      // системное окно ввода кода с экрана дисплея) - лучше на подключении, чем на первом Save.
      await _config!.read();
      device.connectionState.listen((s) {
        if (s == BluetoothConnectionState.disconnected) _set(LinkState.disconnected);
      });
      _set(LinkState.connected);
    } catch (_) {
      _set(LinkState.disconnected);
      rethrow;
    }
  }

  @override
  Future<void> disconnect() async {
    await _device?.disconnect();
    _set(LinkState.disconnected);
  }

  Future<void> _write(BluetoothCharacteristic? c, Map<String, dynamic> json) async {
    if (c == null || _state != LinkState.connected) throw StateError('Display not connected');
    // allowLongWrite: конфиг (до ~400 байт) длиннее MTU - иначе запись отклоняется.
    await c.write(utf8.encode(jsonEncode(json)), allowLongWrite: true);
  }

  @override
  Future<void> sendConfig(DisplayConfig config) => _write(_config, config.toProtocolJson());

  @override
  Future<void> setTime(DateTime now) => _write(_command, {
        'cmd': 'set_time',
        'epoch': now.millisecondsSinceEpoch ~/ 1000,
        'tz_offset_min': now.timeZoneOffset.inMinutes,
      });
}
