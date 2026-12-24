import '../../domain/deterministic_engine.dart';

String formatRupiah(int amount) => DeterministicEngine.formatRupiahPlain(amount);

String formatKg(double kg) =>
    kg % 1.0 == 0.0 ? '${kg.toInt()} kg' : '${kg.toStringAsFixed(1).replaceAll('.', ',')} kg';

String formatHour(double hour) {
  final h = hour.floor();
  final m = ((hour - h) * 60).round();
  return '${h.toString().padLeft(2, '0')}.${m.toString().padLeft(2, '0')}';
}

String formatPercent(double ratio) =>
    '${(ratio * 100).toStringAsFixed(1).replaceAll('.', ',')}%';

