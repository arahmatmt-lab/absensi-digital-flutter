import 'package:flutter/material.dart';

import '../../models.dart';
import '../../services/api_service.dart';
import '../../theme.dart';
import '../../utils.dart';
import '../../widgets/common.dart';

class AdminAnggota extends StatefulWidget {
  const AdminAnggota({super.key});
  @override
  State<AdminAnggota> createState() => _AdminAnggotaState();
}

class _AdminAnggotaState extends State<AdminAnggota> {
  bool _loading = true;
  List<UserItem> _users = [];
  List<RiwayatItem> _riwayat = [];

  @override
  void initState() {
    super.initState();
    _load();
  }

  Future<void> _load() async {
    final r = await Future.wait([
      ApiService.get({'action': 'getUsers'}),
      ApiService.get({'action': 'getAllRiwayat'}),
    ]);
    if (!mounted) return;
    setState(() {
      _users = r[0]['success'] == true && r[0]['data'] is List
          ? (r[0]['data'] as List)
              .map((e) => UserItem.fromJson(Map<String, dynamic>.from(e)))
              .toList()
          : [];
      _riwayat = r[1]['success'] == true && r[1]['riwayat'] is List
          ? (r[1]['riwayat'] as List)
              .map((e) => RiwayatItem.fromJson(Map<String, dynamic>.from(e)))
              .toList()
          : [];
      _loading = false;
    });
  }

  int _count(String username, String status) => _riwayat
      .where((r) => r.username == username && r.status.toLowerCase() == status.toLowerCase())
      .length;

  Future<void> _hapus(UserItem u) async {
    final ok = await confirmDialog(context, 'Hapus akun',
        "Hapus akun '${u.username}'? Riwayat absennya tidak ikut terhapus.",
        okText: 'Hapus');
    if (!ok) return;
    final res = await ApiService.post({'action': 'deleteUser', 'username': u.username});
    if (!mounted) return;
    if (res['success'] != true) {
      showSnack(context, '${res['message'] ?? 'Gagal menghapus akun.'}', error: true);
      return;
    }
    _load();
  }

  @override
  Widget build(BuildContext context) {
    if (_loading) return const Center(child: CircularProgressIndicator());
    final latest = _riwayat.take(100).toList();
    return RefreshIndicator(
      onRefresh: _load,
      child: ListView(
        padding: const EdgeInsets.all(16),
        children: [
          const Text('Anggota', style: TextStyle(fontSize: 22, fontWeight: FontWeight.w700)),
          const SizedBox(height: 10),
          if (_users.isEmpty) const EmptyState('Belum ada anggota.'),
          for (final u in _users)
            Padding(
              padding: const EdgeInsets.only(bottom: 10),
              child: Card(
                child: Padding(
                  padding: const EdgeInsets.fromLTRB(16, 12, 8, 12),
                  child: Row(
                    children: [
                      Expanded(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text(u.nama,
                                style: const TextStyle(
                                    fontSize: 15, fontWeight: FontWeight.w600)),
                            Text('@${u.username} · ${u.role}',
                                style: const TextStyle(
                                    fontSize: 12, color: AppColors.inkSoft)),
                            const SizedBox(height: 8),
                            Wrap(spacing: 6, children: [
                              _mini('Hadir', _count(u.username, 'Hadir')),
                              _mini('Sakit', _count(u.username, 'Sakit')),
                              _mini('Izin', _count(u.username, 'Izin')),
                            ]),
                          ],
                        ),
                      ),
                      IconButton(
                        tooltip: 'Hapus',
                        icon: const Icon(Icons.delete_outline, color: AppColors.danger),
                        onPressed: () => _hapus(u),
                      ),
                    ],
                  ),
                ),
              ),
            ),
          const SizedBox(height: 16),
          const Text('Riwayat Absen Terbaru',
              style: TextStyle(fontSize: 18, fontWeight: FontWeight.w700)),
          const SizedBox(height: 10),
          if (latest.isEmpty)
            const EmptyState('Belum ada riwayat absen.')
          else
            Card(
              child: Column(
                children: [
                  for (final r in latest)
                    ListTile(
                      dense: true,
                      title: Text(r.nama),
                      subtitle: Text('${formatTanggalIso(r.tanggal)} · ${formatJam(r.jam)}'),
                      trailing: StatusChip(r.status),
                    ),
                ],
              ),
            ),
        ],
      ),
    );
  }

  Widget _mini(String label, int v) => Container(
        padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 3),
        decoration: BoxDecoration(
            color: statusSoft(label), borderRadius: BorderRadius.circular(20)),
        child: Text('$label $v',
            style: TextStyle(fontSize: 11, color: statusColor(label))),
      );
}
