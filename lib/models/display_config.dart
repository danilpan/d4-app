import 'gauge.dart';

enum TempUnit { c('C', '°C'), f('F', '°F');
  const TempUnit(this.id, this.label); final String id; final String label; }

enum PressureUnit { bar('bar', 'bar'), psi('psi', 'psi'), kpa('kpa', 'kPa');
  const PressureUnit(this.id, this.label); final String id; final String label; }

enum VolumeUnit { liters('L', 'Liters'), quarts('qt', 'Quarts');
  const VolumeUnit(this.id, this.label); final String id; final String label; }

/// Настройки дисплея. [gaugeOrder] - ВСЕ виджеты в порядке показа,
/// [enabled] - какие из них включены (на дисплей уходят только включённые,
/// в этом порядке).
class DisplayConfig {
  DisplayConfig({
    List<Gauge>? gaugeOrder,
    Set<Gauge>? enabled,
    this.temp = TempUnit.c,
    this.pressure = PressureUnit.bar,
    this.volume = VolumeUnit.liters,
    this.brightness = 80,
  })  : gaugeOrder = gaugeOrder ?? List.of(Gauge.values),
        enabled = enabled ?? {...Gauge.values};

  List<Gauge> gaugeOrder;
  Set<Gauge> enabled;
  TempUnit temp;
  PressureUnit pressure;
  VolumeUnit volume;
  int brightness; // 5..100, %

  List<Gauge> get activeGauges => [for (final g in gaugeOrder) if (enabled.contains(g)) g];

  /// Формат из docs/ble_protocol.md (Config).
  Map<String, dynamic> toProtocolJson() => {
        'v': 1,
        'gauges': [for (final g in activeGauges) g.id],
        'units': {'temp': temp.id, 'pressure': pressure.id, 'volume': volume.id},
        'brightness': brightness,
      };

  /// Локальное хранение: сохраняет и порядок выключенных виджетов.
  Map<String, dynamic> toStorageJson() => {
        'order': [for (final g in gaugeOrder) g.id],
        'enabled': [for (final g in enabled) g.id],
        'temp': temp.id,
        'pressure': pressure.id,
        'volume': volume.id,
        'brightness': brightness,
      };

  factory DisplayConfig.fromStorageJson(Map<String, dynamic> j) {
    final order = <Gauge>[];
    for (final id in (j['order'] as List? ?? const [])) {
      final g = Gauge.fromId(id as String);
      if (g != null && !order.contains(g)) order.add(g);
    }
    // Виджеты, появившиеся в новой версии приложения, дописываем в конец.
    for (final g in Gauge.values) {
      if (!order.contains(g)) order.add(g);
    }
    final enabled = <Gauge>{
      for (final id in (j['enabled'] as List? ?? [for (final g in Gauge.values) g.id]))
        if (Gauge.fromId(id as String) != null) Gauge.fromId(id)!,
    };
    T pick<T>(List<T> values, String Function(T) id, Object? v, T fallback) {
      for (final x in values) {
        if (id(x) == v) return x;
      }
      return fallback;
    }

    return DisplayConfig(
      gaugeOrder: order,
      enabled: enabled,
      temp: pick(TempUnit.values, (e) => e.id, j['temp'], TempUnit.c),
      pressure: pick(PressureUnit.values, (e) => e.id, j['pressure'], PressureUnit.bar),
      volume: pick(VolumeUnit.values, (e) => e.id, j['volume'], VolumeUnit.liters),
      brightness: ((j['brightness'] as num?) ?? 80).round().clamp(5, 100),
    );
  }
}
