import 'package:flutter/material.dart';
import '../../models.dart';
import '../../services/api_service.dart';
import '../../services/session_store.dart';
import '../../theme.dart';
import '../../utils.dart';
import '../../widgets/common.dart';

class RiwayatScreen extends StatefulWidget {
  const RiwayatScreen({super.key});
  @override
  State<RiwayatScreen> createState() => _RiwayatScreenState();
}

class _RiwayatScreenState extends State<RiwayatScreen> {
  bool _loading = true;
  Map<String, List<RiwayatItem>> _grouped = {};

  @override
  void initState() {
    super.initState();
    _load();
  }

  Future<void> _load() async {
    final res = await ApiService.get(
        {'action': 'getRiwayat', 'username': SessionStore.current.value!.username});
    if (!mounted) return;
    final grouped = <String, List<RiwayatItem>>{};
    if (res['success'] == true && res['riwayat'] is List) {
      for (final e in res['riwayat'] as List) {
        final item = RiwayatItem.fromJson(Map<String, dynamic>.from(e));
        grouped.putIfAbsent(bulanTahun(item.tanggal), () => []).add(item);
      }
    }
    setState(() {
      _grouped = grouped;
      _loading = false;
    });
  }

  @override
  Widget build(BuildContext context) {
    if (_loading) return const Center(child: CircularProgressIndicator());
    return RefreshIndicator(
      onRefresh: _load,
      child: _grouped.isEmpty
          ? ListView(children: const [EmptyState('Belum ada riwayat absen.')])
          : ListView(
              padding: const EdgeInsets.all(16),
              children: _grouped.entries.map((e) {
                return Padding(
                  padding: const EdgeInsets.only(bottom: 10),
                  child: Card(
                    clipBehavior: Clip.antiAlias,
                    child: Theme(
                      data: Theme.of(context).copyWith(dividerColor: Colors.transparent),
                      child: ExpansionTile(
                        initiallyExpanded: e.key == _grouped.keys.first,
                        title: Text('${e.key} (${e.value.length} Absen)',
                            style: const TextStyle(fontWeight: FontWeight.w600)),
                        children: e.value
                            .map((r) => ListTile(
                                  dense: true,
                                  title: Text(formatTanggalIso(r.tanggal)),
                                  subtitle: Text(
                                      '${formatJam(r.jam)}${r.rapatNama.isNotEmpty ? ' · ${r.rapatNama}' : ''}',
                                      style: const TextStyle(color: AppColors.inkSoft)),
                                  trailing: StatusChip(r.status),
                                ))
                            .toList(),
                      ),
                    ),
                  ),
                );
              }).toList(),
            ),
    );
  }
}
