import 'dart:math' as math;
import 'package:flutter/material.dart';

import '../../models.dart';
import '../../services/api_service.dart';
import '../../theme.dart';
import '../../utils.dart';
import '../../widgets/common.dart';
import '../../widgets/rapat_dialogs.dart';

class AdminDashboard extends StatefulWidget {
  const AdminDashboard({super.key});
  @override
  State<AdminDashboard> createState() => _AdminDashboardState();
}

class _AdminDashboardState extends State<AdminDashboard> {
  bool _loading = true;
  int _total = 0, _hadir = 0, _tidakHadir = 0, _belum = 0, _aktifCount = 0;
  Rapat? _active;

  @override
  void initState() {
    super.initState();
    _load();
  }

  Future<void> _load() async {
    final r = await Future.wait([
      ApiService.get({'action': 'getUsers'}),
      ApiService.get({'action': 'getAllRiwayat'}),
      ApiService.get({'action': 'getRapatList'}),
    ]);
    if (!mounted) return;

    final users = r[0]['success'] == true && r[0]['data'] is List ? r[0]['data'] as List : [];
    final riwayat = r[1]['success'] == true && r[1]['riwayat'] is List
        ? (r[1]['riwayat'] as List)
            .map((e) => RiwayatItem.fromJson(Map<String, dynamic>.from(e)))
            .toList()
        : <RiwayatItem>[];
    final rapat = r[2]['success'] == true && r[2]['rapatList'] is List
        ? (r[2]['rapatList'] as List)
            .map((e) => Rapat.fromJson(Map<String, dynamic>.from(e)))
            .toList()
        : <Rapat>[];

    final today = todayString();
    final todays = riwayat.where((i) => isSameTanggal(i.tanggal, today)).toList();
    final hadir = todays.where((i) => i.status.trim().toLowerCase() == 'hadir').length;
    final tidakHadir = todays.where((i) {
      final s = i.status.trim().toLowerCase();
      return s == 'sakit' || s == 'izin';
    }).length;
    final uniqueAbsen = todays.map((i) => i.username.isNotEmpty ? i.username : i.nama).toSet().length;
    final aktif = rapat.where((x) => x.berlangsung).toList();

    setState(() {
      _total = users.length;
      _hadir = hadir;
      _tidakHadir = tidakHadir;
      _belum = math.max(0, users.length - uniqueAbsen);
      _aktifCount = aktif.length;
      _active = aktif.isEmpty ? null : aktif.first;
      _loading = false;
    });
  }

  Future<void> _mulaiRapat() async {
    final rapat = await showBuatRapatDialog(context);
    if (rapat == null || !mounted) return;
    await _load();
    if (!mounted) return;
    final ended = await showQrRapatDialog(context, rapat);
    if (ended == true) _load();
  }

  Future<void> _akhiri() async {
    final a = _active;
    if (a == null) return;
    final ok = await confirmDialog(context, 'Akhiri Rapat',
        'Yakin ingin mengakhiri rapat ini? QR absen akan dinonaktifkan.');
    if (!ok) return;
    final res = await ApiService.post({'action': 'endRapat', 'id': a.id});
    if (!mounted) return;
    if (res['success'] != true) {
      showSnack(context, '${res['message'] ?? 'Gagal mengakhiri rapat.'}', error: true);
      return;
    }
    _load();
  }

  @override
  Widget build(BuildContext context) {
    if (_loading) return const Center(child: CircularProgressIndicator());
    return RefreshIndicator(
      onRefresh: _load,
      child: ListView(
        padding: const EdgeInsets.all(16),
        children: [
          const Text('Dashboard Admin',
              style: TextStyle(fontSize: 22, fontWeight: FontWeight.w700)),
          const SizedBox(height: 14),
          GridView.count(
            crossAxisCount: 2,
            shrinkWrap: true,
            physics: const NeverScrollableScrollPhysics(),
            crossAxisSpacing: 10,
            mainAxisSpacing: 10,
            childAspectRatio: 1.9,
            children: [
              StatTile(label: 'Total anggota', value: '$_total'),
              StatTile(
                  label: 'Hadir hari ini',
                  value: '$_hadir',
                  color: AppColors.hadir,
                  bg: AppColors.hadirSoft),
              StatTile(
                  label: 'Belum absen',
                  value: '$_belum',
                  color: AppColors.sakit,
                  bg: AppColors.sakitSoft),
              StatTile(
                  label: 'Pertemuan aktif',
                  value: '$_aktifCount',
                  color: AppColors.izin,
                  bg: AppColors.izinSoft),
            ],
          ),
          const SizedBox(height: 16),
          Card(
            child: Padding(
              padding: const EdgeInsets.all(16),
              child: Row(
                children: [
                  SizedBox(
                    width: 120,
                    height: 120,
                    child: CustomPaint(
                      painter: _DonutPainter(_hadir, _tidakHadir, _belum),
                      child: Center(
                        child: Text('$_hadir',
                            style: const TextStyle(
                                fontSize: 26, fontWeight: FontWeight.w700)),
                      ),
                    ),
                  ),
                  const SizedBox(width: 20),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        _legend(AppColors.hadir, 'Hadir', _hadir),
                        _legend(AppColors.danger, 'Sakit / Izin', _tidakHadir),
                        _legend(AppColors.inkSoft, 'Belum absen', _belum),
                      ],
                    ),
                  ),
                ],
              ),
            ),
          ),
          const SizedBox(height: 16),
          Card(
            child: Padding(
              padding: const EdgeInsets.all(16),
              child: _active == null ? _noActive() : _activeCard(_active!),
            ),
          ),
        ],
      ),
    );
  }

  Widget _legend(Color c, String label, int v) => Padding(
        padding: const EdgeInsets.symmetric(vertical: 4),
        child: Row(children: [
          Container(
              width: 12,
              height: 12,
              decoration: BoxDecoration(color: c, shape: BoxShape.circle)),
          const SizedBox(width: 8),
          Expanded(child: Text(label)),
          Text('$v', style: const TextStyle(fontWeight: FontWeight.w700)),
        ]),
      );

  Widget _noActive() => Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          const Text('Rapat aktif', style: TextStyle(fontWeight: FontWeight.w700)),
          const SizedBox(height: 6),
          const Text('Tidak ada rapat aktif.',
              style: TextStyle(color: AppColors.inkSoft)),
          const SizedBox(height: 12),
          FilledButton(onPressed: _mulaiRapat, child: const Text('Mulai Rapat')),
        ],
      );

  Widget _activeCard(Rapat a) => Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Row(
            children: [
              const Expanded(
                  child: Text('Rapat aktif',
                      style: TextStyle(fontWeight: FontWeight.w700))),
              Container(
                padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
                decoration: BoxDecoration(
                    color: AppColors.hadirSoft, borderRadius: BorderRadius.circular(20)),
                child: const Text('Sedang berlangsung',
                    style: TextStyle(color: AppColors.hadir, fontSize: 12)),
              ),
            ],
          ),
          const SizedBox(height: 8),
          Text(a.namaRapat, style: const TextStyle(fontSize: 16, fontWeight: FontWeight.w600)),
          Text('Pertemuan ke-${a.pertemuanKe} · ${formatTanggalPendek(a.tanggal)}',
              style: const TextStyle(color: AppColors.inkSoft)),
          const SizedBox(height: 12),
          OutlinedButton.icon(
            icon: const Icon(Icons.qr_code_2),
            label: const Text('Tampilkan QR'),
            onPressed: () async {
              final ended = await showQrRapatDialog(context, a);
              if (ended == true) _load();
            },
          ),
          const SizedBox(height: 8),
          TextButton(
            onPressed: _akhiri,
            child: const Text('Akhiri Rapat', style: TextStyle(color: AppColors.danger)),
          ),
        ],
      );
}

class _DonutPainter extends CustomPainter {
  final int hadir, tidakHadir, belum;
  _DonutPainter(this.hadir, this.tidakHadir, this.belum);

  @override
  void paint(Canvas canvas, Size size) {
    final total = hadir + tidakHadir + belum;
    final rect = Offset.zero & size;
    final stroke = 16.0;
    final r = rect.deflate(stroke / 2);
    final paint = Paint()
      ..style = PaintingStyle.stroke
      ..strokeWidth = stroke;

    if (total == 0) {
      paint.color = AppColors.line;
      canvas.drawArc(r, 0, math.pi * 2, false, paint);
      return;
    }
    var start = -math.pi / 2;
    void seg(int v, Color c) {
      if (v == 0) return;
      final sweep = (v / total) * math.pi * 2;
      paint.color = c;
      canvas.drawArc(r, start, sweep, false, paint);
      start += sweep;
    }

    seg(hadir, AppColors.hadir);
    seg(tidakHadir, AppColors.danger);
    seg(belum, AppColors.inkSoft);
  }

  @override
  bool shouldRepaint(covariant _DonutPainter old) =>
      old.hadir != hadir || old.tidakHadir != tidakHadir || old.belum != belum;
}
