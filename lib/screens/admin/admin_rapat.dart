import 'package:flutter/material.dart';

import '../../models.dart';
import '../../services/api_service.dart';
import '../../theme.dart';
import '../../utils.dart';
import '../../widgets/common.dart';
import '../../widgets/rapat_dialogs.dart';

class AdminRapat extends StatefulWidget {
  const AdminRapat({super.key});
  @override
  State<AdminRapat> createState() => _AdminRapatState();
}

class _AdminRapatState extends State<AdminRapat> {
  bool _loading = true;
  List<Rapat> _list = [];

  @override
  void initState() {
    super.initState();
    _load();
  }

  Future<void> _load() async {
    final res = await ApiService.get({'action': 'getRapatList'});
    if (!mounted) return;
    setState(() {
      _list = res['success'] == true && res['rapatList'] is List
          ? (res['rapatList'] as List)
              .map((e) => Rapat.fromJson(Map<String, dynamic>.from(e)))
              .toList()
              .reversed
              .toList() // terbaru di atas
          : [];
      _loading = false;
    });
  }

  Future<void> _buat() async {
    final rapat = await showBuatRapatDialog(context);
    if (rapat == null || !mounted) return;
    await _load();
    if (!mounted) return;
    final ended = await showQrRapatDialog(context, rapat);
    if (ended == true) _load();
  }

  Future<void> _hapus(Rapat r) async {
    final ok = await confirmDialog(context, 'Hapus Rapat',
        'Yakin ingin menghapus rapat ini? Data yang dihapus tidak bisa dikembalikan.',
        okText: 'Hapus');
    if (!ok) return;
    final res = await ApiService.post({'action': 'deleteRapat', 'id': r.id});
    if (!mounted) return;
    if (res['success'] != true) {
      showSnack(context, '${res['message'] ?? 'Gagal menghapus rapat.'}', error: true);
      return;
    }
    _load();
  }

  void _lihat(Rapat r) {
    showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      showDragHandle: true,
      builder: (_) => _DetailRapatSheet(rapat: r, onChanged: _load),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Colors.transparent,
      floatingActionButton: FloatingActionButton.extended(
        backgroundColor: AppColors.brand,
        foregroundColor: Colors.white,
        onPressed: _buat,
        icon: const Icon(Icons.add),
        label: const Text('Mulai Rapat'),
      ),
      body: _loading
          ? const Center(child: CircularProgressIndicator())
          : RefreshIndicator(
              onRefresh: _load,
              child: _list.isEmpty
                  ? ListView(children: const [EmptyState('Belum ada rapat.')])
                  : ListView.separated(
                      padding: const EdgeInsets.fromLTRB(16, 16, 16, 90),
                      itemCount: _list.length,
                      separatorBuilder: (_, __) => const SizedBox(height: 10),
                      itemBuilder: (_, i) {
                        final r = _list[i];
                        return Card(
                          child: ListTile(
                            onTap: () => _lihat(r),
                            title: Text(r.namaRapat,
                                style: const TextStyle(fontWeight: FontWeight.w600)),
                            subtitle: Text(
                                'Pertemuan ke-${r.pertemuanKe} · ${formatTanggalPendek(r.tanggal)}'),
                            trailing: Row(
                              mainAxisSize: MainAxisSize.min,
                              children: [
                                _statusPill(r),
                                IconButton(
                                  icon: const Icon(Icons.delete_outline,
                                      color: AppColors.danger),
                                  onPressed: () => _hapus(r),
                                ),
                              ],
                            ),
                          ),
                        );
                      },
                    ),
            ),
    );
  }

  Widget _statusPill(Rapat r) {
    final aktif = r.berlangsung;
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 3),
      decoration: BoxDecoration(
        color: aktif ? AppColors.hadirSoft : AppColors.line,
        borderRadius: BorderRadius.circular(20),
      ),
      child: Text(aktif ? 'Berlangsung' : 'Selesai',
          style: TextStyle(
              fontSize: 11, color: aktif ? AppColors.hadir : AppColors.inkSoft)),
    );
  }
}

class _DetailRapatSheet extends StatefulWidget {
  final Rapat rapat;
  final VoidCallback onChanged;
  const _DetailRapatSheet({required this.rapat, required this.onChanged});
  @override
  State<_DetailRapatSheet> createState() => _DetailRapatSheetState();
}

class _DetailRapatSheetState extends State<_DetailRapatSheet> {
  bool _loading = true;
  List<RiwayatItem> _items = [];

  @override
  void initState() {
    super.initState();
    _load();
  }

  Future<void> _load() async {
    final res = await ApiService.get({'action': 'getAllRiwayat'});
    if (!mounted) return;
    setState(() {
      _items = res['success'] == true && res['riwayat'] is List
          ? (res['riwayat'] as List)
              .map((e) => RiwayatItem.fromJson(Map<String, dynamic>.from(e)))
              .where((i) => i.rapatId == widget.rapat.id)
              .toList()
          : [];
      _loading = false;
    });
  }

  @override
  Widget build(BuildContext context) {
    return SafeArea(
      child: ConstrainedBox(
        constraints: BoxConstraints(maxHeight: MediaQuery.of(context).size.height * 0.75),
        child: Padding(
          padding: const EdgeInsets.fromLTRB(16, 0, 16, 16),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              Text('Absensi: ${widget.rapat.namaRapat}',
                  style: const TextStyle(fontSize: 18, fontWeight: FontWeight.w700)),
              if (widget.rapat.berlangsung)
                Align(
                  alignment: Alignment.centerLeft,
                  child: TextButton.icon(
                    icon: const Icon(Icons.qr_code_2),
                    label: const Text('Lihat QR'),
                    onPressed: () async {
                      final nav = Navigator.of(context);
                      final ended = await showQrRapatDialog(context, widget.rapat);
                      if (ended == true) {
                        widget.onChanged();
                        nav.pop();
                      }
                    },
                  ),
                ),
              const Divider(),
              Flexible(
                child: _loading
                    ? const Padding(
                        padding: EdgeInsets.all(24),
                        child: Center(child: CircularProgressIndicator()))
                    : _items.isEmpty
                        ? const EmptyState('Belum ada anggota yang absen di rapat ini.')
                        : ListView.builder(
                            shrinkWrap: true,
                            itemCount: _items.length,
                            itemBuilder: (_, i) {
                              final it = _items[i];
                              return ListTile(
                                dense: true,
                                title: Text(it.nama),
                                subtitle: Text(
                                    '${formatTanggalIso(it.tanggal)} · ${formatJam(it.jam)}'),
                                trailing: StatusChip(it.status),
                              );
                            },
                          ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
