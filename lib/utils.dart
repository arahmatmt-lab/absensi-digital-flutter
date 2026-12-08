import 'package:intl/intl.dart';

/// Ubah berbagai format tanggal dari Google Sheets menjadi yyyy-MM-dd.
String normalizeTanggal(String raw) {
  final s = raw.trim();
  if (s.isEmpty) return '';
  if (RegExp(r'^\d{4}-\d{2}-\d{2}$').hasMatch(s)) return s;

  DateTime? d;
  if (s.contains('/')) {
    final p = s.split('/');
    if (p.length == 3) {
      final a = int.tryParse(p[0]);
      final b = int.tryParse(p[1]);
      final c = int.tryParse(p[2]);
      if (a != null && b != null && c != null) {
        d = DateTime(c, b, a); // dd/MM/yyyy
      }
    }
  }
  d ??= DateTime.tryParse(s)?.toLocal();
  if (d == null) return '';
  return DateFormat('yyyy-MM-dd').format(d);
}

String todayString() => DateFormat('yyyy-MM-dd').format(DateTime.now());

bool isSameTanggal(String raw, String target) => normalizeTanggal(raw) == target;

/// Tanggal tampilan, contoh: 5 Jul 2026.
String formatTanggalPendek(String raw) {
  final n = normalizeTanggal(raw);
  if (n.isEmpty) return raw.isEmpty ? '-' : raw;
  return DateFormat('d MMM yyyy', 'id_ID').format(DateTime.parse(n));
}

String formatTanggalIso(String raw) {
  final n = normalizeTanggal(raw);
  return n.isEmpty ? (raw.isEmpty ? '-' : raw) : n;
}

/// Jam dari nilai Sheets (bisa "1899-12-30T09:02:00.000Z" atau "09:02:11").
String formatJam(String raw) {
  if (raw.isEmpty) return '-';
  if (raw.contains('T') && raw.length >= 16) return raw.substring(11, 16);
  return raw.length >= 5 ? raw.substring(0, 5) : raw;
}

String bulanTahun(String raw) {
  final n = normalizeTanggal(raw);
  if (n.isEmpty) return 'Bulan Tidak Diketahui';
  return DateFormat('MMMM yyyy', 'id_ID').format(DateTime.parse(n));
}
