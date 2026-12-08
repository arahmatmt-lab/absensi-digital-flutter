import 'package:flutter/material.dart';
import '../../services/api_service.dart';
import '../../services/session_store.dart';
import '../../theme.dart';
import '../../widgets/common.dart';

class UserDashboard extends StatefulWidget {
  const UserDashboard({super.key});
  @override
  State<UserDashboard> createState() => _UserDashboardState();
}

class _UserDashboardState extends State<UserDashboard> {
  String _statusText = 'Memuat...';
  bool _sudahAbsen = false;
  int _hadir = 0, _sakit = 0, _izin = 0;

  @override
  void initState() {
    super.initState();
    _load();
  }

  Future<void> _load() async {
    final username = SessionStore.current.value!.username;
    final results = await Future.wait([
      ApiService.get({'action': 'cekHariIni', 'username': username}),
      ApiService.get({'action': 'getRiwayat', 'username': username}),
    ]);
    if (!mounted) return;
    final cek = results[0];
    final rw = results[1];
    setState(() {
      if (cek['success'] == true && cek['sudahAbsen'] == true) {
        _sudahAbsen = true;
        _statusText = 'Kamu sudah absen hari ini — ${cek['status']}';
      } else {
        _sudahAbsen = false;
        _statusText = 'Kamu belum absen hari ini. Buka tab Scan untuk isi absen.';
      }
      if (rw['success'] == true && rw['rekap'] is Map) {
        final r = rw['rekap'] as Map;
        _hadir = (r['Hadir'] ?? 0) as int;
        _sakit = (r['Sakit'] ?? 0) as int;
        _izin = (r['Izin'] ?? 0) as int;
      }
    });
  }

  @override
  Widget build(BuildContext context) {
    final nama = SessionStore.current.value?.nama ?? '';
    return RefreshIndicator(
      onRefresh: _load,
      child: ListView(
        padding: const EdgeInsets.all(16),
        children: [
          Text('Halo, $nama',
              style: const TextStyle(fontSize: 22, fontWeight: FontWeight.w700)),
          const SizedBox(height: 16),
          Card(
            child: Padding(
              padding: const EdgeInsets.all(16),
              child: Row(
                children: [
                  Icon(_sudahAbsen ? Icons.check_circle : Icons.info_outline,
                      color: _sudahAbsen ? AppColors.hadir : AppColors.sakit),
                  const SizedBox(width: 12),
                  Expanded(child: Text(_statusText)),
                ],
              ),
            ),
          ),
          const SizedBox(height: 16),
          const Text('Rekap kehadiran kamu',
              style: TextStyle(fontWeight: FontWeight.w600, color: AppColors.inkSoft)),
          const SizedBox(height: 8),
          Row(
            children: [
              Expanded(
                  child: StatTile(
                      label: 'Hadir',
                      value: '$_hadir',
                      color: AppColors.hadir,
                      bg: AppColors.hadirSoft)),
              const SizedBox(width: 10),
              Expanded(
                  child: StatTile(
                      label: 'Sakit',
                      value: '$_sakit',
                      color: AppColors.sakit,
                      bg: AppColors.sakitSoft)),
              const SizedBox(width: 10),
              Expanded(
                  child: StatTile(
                      label: 'Izin',
                      value: '$_izin',
                      color: AppColors.izin,
                      bg: AppColors.izinSoft)),
            ],
          ),
        ],
      ),
    );
  }
}
