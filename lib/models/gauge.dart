/// Виджеты (gauge), которые можно показать на дисплее. [id] - идентификатор в
/// BLE-протоколе (docs/ble_protocol.md), не менять без синхронизации с прошивкой.
enum Gauge {
  suspHeight('susp_height', 'Suspension heights'),
  coolant('coolant', 'Coolant temperature'),
  oilTemp('oil_temp', 'Engine oil temperature'),
  transTemp('trans_temp', 'Transmission temperature'),
  oilLevel('oil_level', 'Engine oil volume'),
  compressorTemp('compressor_temp', 'Air compressor temperature'),
  galleryPressure('gallery_pressure', 'Gallery pressure'),
  rpm('rpm', 'RPM'),
  speed('speed', 'Speed'),
  map('map', 'MAP'),
  intakeTemp('intake_temp', 'Intake temperature'),
  engineLoad('engine_load', 'Engine load'),
  throttle('throttle', 'Throttle position'),
  ignitionAngle('ignition_angle', 'Ignition angle'),
  estGear('est_gear', 'Estimated gear'),
  terrain('terrain', 'Terrain Response'),
  photo('photo', 'Photo');

  const Gauge(this.id, this.title);
  final String id;
  final String title;

  static Gauge? fromId(String id) {
    for (final g in Gauge.values) {
      if (g.id == id) return g;
    }
    return null;
  }
}
