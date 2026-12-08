import 'package:flutter/material.dart';
import 'package:intl/intl.dart';
import 'package:qr_flutter/qr_flutter.dart';

import '../models.dart';
import '../services/api_service.dart';
import '../theme.dart';
import '../utils.dart';
import 'common.dart';

/// Dialog form buat rapat baru. Mengembalikan Rapat jika berhasil.
Future<Rapat?> showBuatRapatDialog(BuildContext context) {
  return showDialog<Rapat>(
    context: context,
    builder: (_) => const _BuatRapatDialog(),
  );
}

class _BuatRapatDialog extends StatefulWidget {
  const _BuatRapatDialog();
  @override
  State<_BuatRapatDialog> createState() => _BuatRapatDialogState();
}

class _BuatRapatDialogState extends State<_BuatRapatDialog> {
  final _nama = TextEditingController();
  final _ke = TextEditingController();
  DateTime? _tanggal;
  bool _loading = false;

  @override
  void dispose() {
    _nama.dispose();
    _ke.dispose();
    super.dispose();
  }

  Future<void> _pickDate() async {
    final d = await showDatePicker(
      context: context,
      initialDate: _tanggal ?? DateTime.now(),
      firstDate: DateTime(2020),
      lastDate: DateTime(2100),
    );
    if (d != null) setState(() => _tanggal = d);
  }

  Future<void> _submit() async {
    final nama = _nama.text.trim();
    final ke = _ke.text.trim();
    if (nama.isEmpty || ke.isEmpty || _tanggal == null) {
      showSnack(context, 'Mohon isi Nama Rapat, Pertemuan ke-, dan Tanggal.', error: true);
      return;
    }
    setState(() => _loading = true);
    final res = await ApiService.post({
      'action': 'createRapat',
      'namaRapat': nama,
      'pertemuanKe': ke,
      'tanggal': DateFormat('yyyy-MM-dd').format(_tanggal!),
    });
    if (!mounted) return;
    setState(() => _loading = false);
    if (res['success'] != true || res['rapat'] == null) {
      showSnack(context, '${res['message'] ?? 'Gagal membuat rapat.'}', error: true);
      return;
    }
    Navigator.pop(context, Rapat.fromJson(Map<String, dynamic>.from(res['rapat'])));
  }

  @override
  Widget build(BuildContext context) {
    return AlertDialog(
      title: const Text('Mulai Rapat Baru'),
      content: SingleChildScrollView(
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            TextField(
              controller: _nama,
              decoration: const InputDecoration(labelText: 'Nama rapat'),
            ),
            const SizedBox(height: 12),
            TextField(
              controller: _ke,
              keyboardType: TextInputType.number,
              decoration: const InputDecoration(labelText: 'Pertemuan ke-'),
            ),
            const SizedBox(height: 12),
            InkWell(
              onTap: _pickDate,
              child: InputDecorator(
                decoration: const InputDecoration(labelText: 'Tanggal'),
                child: Text(_tanggal == null
                    ? 'Pilih tanggal'
                    : DateFormat('d MMMM yyyy', 'id_ID').format(_tanggal!)),
              ),
            ),
          ],
        ),
      ),
      actions: [
        TextButton(
          onPressed: _loading ? null : () => Navigator.pop(context),
          child: const Text('Batal'),
        ),
        FilledButton(
          style: FilledButton.styleFrom(minimumSize: const Size(110, 42)),
          onPressed: _loading ? null : _submit,
          child: Text(_loading ? 'Menyimpan...' : 'Buat QR'),
        ),
      ],
    );
  }
}

/// Menampilkan QR rapat. Mengembalikan true jika rapat diakhiri.
Future<bool?> showQrRapatDialog(BuildContext context, Rapat rapat) {
  return showDialog<bool>(
    context: context,
    builder: (ctx) => AlertDialog(
      title: const Text('QR Absen Rapat'),
      content: SingleChildScrollView(
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Container(
              padding: const EdgeInsets.all(8),
              color: Colors.white,
              // Isi QR hanya ID rapat — sama seperti versi web.
              child: QrImageView(data: rapat.id, size: 220),
            ),
            const SizedBox(height: 12),
            Text(rapat.namaRapat,
                textAlign: TextAlign.center,
                style: const TextStyle(fontWeight: FontWeight.w700)),
            Text('Pertemuan ke-${rapat.pertemuanKe} · ${formatTanggalPendek(rapat.tanggal)}',
                style: const TextStyle(color: AppColors.inkSoft, fontSize: 13)),
          ],
        ),
      ),
      actions: [
        TextButton(onPressed: () => Navigator.pop(ctx, false), child: const Text('Tutup')),
        if (rapat.berlangsung)
          TextButton(
            onPressed: () async {
              final ok = await confirmDialog(ctx, 'Akhiri Rapat',
                  'Yakin ingin mengakhiri rapat ini? QR absen akan dinonaktifkan.');
              if (!ok) return;
              final res = await ApiService.post({'action': 'endRapat', 'id': rapat.id});
              if (!ctx.mounted) return;
              if (res['success'] != true) {
                showSnack(ctx, '${res['message'] ?? 'Gagal mengakhiri rapat.'}', error: true);
                return;
              }
              Navigator.pop(ctx, true);
            },
            child: const Text('Akhiri Rapat', style: TextStyle(color: AppColors.danger)),
          ),
      ],
    ),
  );
}
