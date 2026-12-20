import 'package:d4_app/models/display_config.dart';
import 'package:d4_app/models/gauge.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  test('protocol json: only enabled gauges, in order', () {
    final c = DisplayConfig()
      ..gaugeOrder = [Gauge.rpm, Gauge.suspHeight, Gauge.coolant, ...Gauge.values.where((g) => ![Gauge.rpm, Gauge.suspHeight, Gauge.coolant].contains(g))]
      ..enabled = {Gauge.suspHeight, Gauge.rpm}
      ..temp = TempUnit.f
      ..brightness = 40;
    final j = c.toProtocolJson();
    expect(j['gauges'], ['rpm', 'susp_height']);
    expect(j['units'], {'temp': 'F', 'pressure': 'bar', 'volume': 'L'});
    expect(j['brightness'], 40);
    expect(j['v'], 1);
  });

  test('storage roundtrip keeps order and adds new gauges', () {
    final c = DisplayConfig()..enabled = {Gauge.speed};
    final back = DisplayConfig.fromStorageJson(c.toStorageJson());
    expect(back.enabled, {Gauge.speed});
    expect(back.gaugeOrder.length, Gauge.values.length);

    final old = DisplayConfig.fromStorageJson({'order': ['rpm', 'bogus'], 'enabled': ['rpm', 'bogus'], 'brightness': 500});
    expect(old.gaugeOrder.first, Gauge.rpm);
    expect(old.gaugeOrder.length, Gauge.values.length);
    expect(old.enabled, {Gauge.rpm});
    expect(old.brightness, 100);
  });
}
