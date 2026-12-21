/// Состояние цепочки телефон - дисплей - OBD-узел, как его видит дисплей
/// (характеристика Status, docs/ble_protocol.md).
class DisplayStatus {
  const DisplayStatus({
    required this.nodeLinked,
    required this.nodeAgeS,
    this.vbat,
    this.dtcPresent = false,
    this.phones = 0,
  });

  final bool nodeLinked;
  final int nodeAgeS; // секунд с последнего подлинного кадра узла; -1 - ещё не было
  final double? vbat;
  final bool dtcPresent;
  final int phones;

  factory DisplayStatus.fromJson(Map<String, dynamic> j) {
    final n = (j['node'] as Map<String, dynamic>?) ?? const {};
    return DisplayStatus(
      nodeLinked: n['linked'] == true,
      nodeAgeS: (n['age_s'] as num?)?.toInt() ?? -1,
      vbat: (n['vbat'] as num?)?.toDouble(),
      dtcPresent: n['dtc'] == true,
      phones: (j['phones'] as num?)?.toInt() ?? 0,
    );
  }
}
