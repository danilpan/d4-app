import 'dart:async';
import 'dart:convert';

import 'package:flutter/foundation.dart';
import 'package:shared_preferences/shared_preferences.dart';

import '../ble/display_link.dart';
import '../ble/photo_codec.dart';
import '../models/display_config.dart';
import '../models/display_status.dart';
import '../models/gauge.dart';

class AppState extends ChangeNotifier {
  AppState(this.link) {
    link.stateStream.listen((st) {
      if (st == LinkState.connected) {
        _startStatusPolling();
      } else {
        _statusTimer?.cancel();
        status = null;
      }
      notifyListeners();
    });
  }

  DisplayStatus? status; // состояние цепочки, пока дисплей подключён
  Timer? _statusTimer;

  void _startStatusPolling() {
    _statusTimer?.cancel();
    Future<void> poll() async {
      try {
        status = await link.readStatus();
      } catch (_) {
        status = null;
      }
      notifyListeners();
    }

    poll();
    _statusTimer = Timer.periodic(const Duration(seconds: 3), (_) => poll());
  }

  @override
  void dispose() {
    _statusTimer?.cancel();
    super.dispose();
  }

  final DisplayLink link;
  DisplayConfig config = DisplayConfig();
  Uint8List? photo; // исходный снимок (превью); на дисплей уходит encodePhoto(photo)
  double? photoProgress; // null - не передаём, иначе доля 0..1
  String? message;  // последний результат действия (для SnackBar)
  bool dirty = false;

  static const _prefsKey = 'display_config';

  Future<void> load() async {
    final p = await SharedPreferences.getInstance();
    final raw = p.getString(_prefsKey);
    if (raw != null) {
      try {
        config = DisplayConfig.fromStorageJson(jsonDecode(raw) as Map<String, dynamic>);
      } catch (_) {/* битые настройки - остаются значения по умолчанию */}
    }
    notifyListeners();
  }

  void _changed() {
    dirty = true;
    notifyListeners();
  }

  void toggleGauge(Gauge g, bool on) {
    on ? config.enabled.add(g) : config.enabled.remove(g);
    _changed();
  }

  void reorder(int oldIndex, int newIndex) {
    final g = config.gaugeOrder.removeAt(oldIndex);
    config.gaugeOrder.insert(newIndex, g);
    _changed();
  }

  void setTemp(TempUnit u) { config.temp = u; _changed(); }
  void setPressure(PressureUnit u) { config.pressure = u; _changed(); }
  void setVolume(VolumeUnit u) { config.volume = u; _changed(); }
  void setBrightness(int v) { config.brightness = v.clamp(5, 100); _changed(); }
  void setPhoto(Uint8List? bytes) { photo = bytes; notifyListeners(); }

  Future<void> connect() async {
    try {
      await link.connect();
      message = 'Connected to ${link.deviceName}';
    } catch (e) {
      message = 'Connection failed: $e';
    }
    notifyListeners();
  }

  Future<void> sendPhoto() async {
    final src = photo;
    if (src == null || photoProgress != null) return;
    photoProgress = 0;
    notifyListeners();
    try {
      final frame = encodePhoto(src);
      await link.sendPhoto(frame, onProgress: (p) {
        photoProgress = p;
        notifyListeners();
      });
      message = 'Photo sent to display';
    } catch (e) {
      message = 'Photo transfer failed: $e';
    }
    photoProgress = null;
    notifyListeners();
  }

  Future<void> syncTime() async {
    try {
      await link.setTime(DateTime.now());
      message = 'Display time synced';
    } catch (e) {
      message = 'Sync failed: $e';
    }
    notifyListeners();
  }

  /// Сохраняет локально и, если дисплей подключён, отправляет.
  Future<void> save() async {
    final p = await SharedPreferences.getInstance();
    await p.setString(_prefsKey, jsonEncode(config.toStorageJson()));
    if (link.state == LinkState.connected) {
      try {
        await link.sendConfig(config);
        dirty = false;
        message = 'Settings saved to display';
      } catch (e) {
        message = 'Saved locally, display write failed: $e';
      }
    } else {
      message = 'Saved locally - connect the display to apply';
    }
    notifyListeners();
  }
}
