String rupiah(int value) {
  final s = value.abs().toString();
  final buf = StringBuffer();
  for (int i = 0; i < s.length; i++) {
    final pos = s.length - i;
    buf.write(s[i]);
    if (pos > 1 && pos % 3 == 1) buf.write('.');
  }
  final out = buf.toString();
  return value < 0 ? '-Rp$out' : 'Rp$out';
}

String rupiahShort(int value) {
  if (value.abs() >= 1000000) {
    final m = value / 1000000;
    return 'Rp${m.toStringAsFixed(m.truncateToDouble() == m ? 0 : 1)}jt';
  }
  if (value.abs() >= 1000) {
    return 'Rp${(value / 1000).toStringAsFixed(0)}rb';
  }
  return rupiah(value);
}
