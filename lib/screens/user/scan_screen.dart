import 'package:flutter/material.dart';
import 'package:mobile_scanner/mobile_scanner.dart';
import 'dart:convert';

import '../../services/api_service.dart';
import '../../services/session_store.dart';
import '../../theme.dart';
import '../../widgets/common.dart';

class ScanScreen extends StatefulWidget {
  const ScanScreen({super.key});
  @override
  State<ScanScreen> createState() => _ScanScreenState();
}

class _ScanScreenState extends State<ScanScreen> {
  MobileScannerController? _controller;
  bool _scanning = false;
  bool _torchOn = false;
  double _zoom = 0.0; // 0.0 - 1.0
  bool _checking = true;
  String? _doneText; // terisi jika sudah absen hari ini
  String? _error;
  bool _handled = false;

  @override
  void initState() {
    super.initState();
    _cekStatusHariIni();
  }

  @override
  void dispose() {
    _controller?.dispose();
    super.dispose();
  }

  Future<void> _cekStatusHariIni() async {
    final res = await ApiService.get(
        {'action': 'cekHariIni', 'username': SessionStore.current.value!.username});
    if (!mounted) return;
    setState(() {
      _checking = false;
      if (res['success'] == true && res['sudahAbsen'] == true) {
        _doneText = 'Kamu sudah absen hari ini — ${res['status']}';
      }
    });
  }

  /// QR bisa berisi ID polos, string ber-quote, atau JSON {tipe:'absen-kkn', rapatId:..}
  String _parseRapatId(String? decoded) {
    final raw = (decoded ?? '').trim();
    if (raw.isEmpty) return '';
    try {
      final parsed = jsonDecode(raw);
      if (parsed is Map && parsed['tipe'] == 'absen-kkn') {
        return '${parsed['rapatId'] ?? ''}'.trim();
      }
      if (parsed is String || parsed is num || parsed is bool) {
        return '$parsed'.trim();
      }
    } catch (_) {}
    return raw.replaceAll(RegExp(r'''^\s*["']?'''), '').replaceAll(RegExp(r'''["']?\s*$'''), '').trim();
  }

  void _startScan() {
    setState(() {
      _error = null;
      _handled = false;
      _torchOn = false;
      _zoom = 0.0;
      _controller?.dispose();
      _controller = MobileScannerController(
        facing: CameraFacing.back,
        detectionSpeed: DetectionSpeed.noDuplicates,
        formats: const [BarcodeFormat.qrCode],
      );
      _scanning = true;
    });
  }

  void _stopScan() {
    final c = _controller;
    setState(() {
      _scanning = false;
      _controller = null;
    });
    WidgetsBinding.instance.addPostFrameCallback((_) => c?.dispose());
  }

  void _onDetect(BarcodeCapture capture) {
    if (_handled) return;
    for (final b in capture.barcodes) {
      final id = _parseRapatId(b.rawValue);
      if (id.isNotEmpty) {
        _handled = true;
        _stopScan();
        _pilihStatus(id);
        return;
      }
    }
    setState(() => _error = 'QR tidak dikenali. Coba atur ulang posisi QR.');
  }

  Future<void> _pilihStatus(String rapatId) async {
    final status = await showModalBottomSheet<String>(
      context: context,
      showDragHandle: true,
      builder: (ctx) => SafeArea(
        child: Padding(
          padding: const EdgeInsets.fromLTRB(20, 0, 20, 20),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              const Text('QR terverifikasi ✓',
                  style: TextStyle(fontSize: 18, fontWeight: FontWeight.w700)),
              const SizedBox(height: 6),
              const Text('Pilih status kehadiran kamu hari ini.',
                  style: TextStyle(color: AppColors.inkSoft)),
              const SizedBox(height: 16),
              for (final s in const ['Hadir', 'Sakit', 'Izin'])
                Padding(
                  padding: const EdgeInsets.only(bottom: 10),
                  child: OutlinedButton.icon(
                    style: OutlinedButton.styleFrom(
                      minimumSize: const Size.fromHeight(48),
                      foregroundColor: statusColor(s),
                      backgroundColor: statusSoft(s),
                      side: BorderSide(color: statusColor(s)),
                    ),
                    icon: Icon(Icons.circle, size: 12, color: statusColor(s)),
                    label: Text(s),
                    onPressed: () => Navigator.pop(ctx, s),
                  ),
                ),
              TextButton(
                  onPressed: () => Navigator.pop(ctx), child: const Text('Batal')),
            ],
          ),
        ),
      ),
    );
    if (status == null || !mounted) return;
    await _submitAbsen(status, rapatId);
  }

  Future<void> _submitAbsen(String status, String rapatId) async {
    showDialog(
      context: context,
      barrierDismissible: false,
      builder: (_) => const Center(child: CircularProgressIndicator()),
    );
    final res = await ApiService.post({
      'action': 'submitAbsen',
      'username': SessionStore.current.value!.username,
      'status': status,
      'rapatId': rapatId,
    });
    if (!mounted) return;
    Navigator.of(context).pop(); // tutup loading
    if (res['success'] != true) {
      showSnack(context, '${res['message'] ?? 'Gagal mencatat absen.'}', error: true);
      return;
    }
    setState(() => _doneText = 'Absen tercatat — $status (${res['jam'] ?? ''})');
  }

  @override
  Widget build(BuildContext context) {
    return ListView(
      padding: const EdgeInsets.all(16),
      children: [
        const Text('ISI ABSEN',
            style: TextStyle(
                fontSize: 12,
                letterSpacing: 1,
                fontWeight: FontWeight.w700,
                color: AppColors.brand)),
        const SizedBox(height: 4),
        const Text('Scan QR untuk absen hari ini',
            style: TextStyle(fontSize: 20, fontWeight: FontWeight.w700)),
        const SizedBox(height: 16),
        if (_checking)
          const Padding(
            padding: EdgeInsets.all(32),
            child: Center(child: CircularProgressIndicator()),
          )
        else if (_doneText != null)
          Card(
            color: AppColors.hadirSoft,
            child: Padding(
              padding: const EdgeInsets.all(16),
              child: Row(children: [
                const Icon(Icons.check_circle, color: AppColors.hadir),
                const SizedBox(width: 12),
                Expanded(child: Text(_doneText!)),
              ]),
            ),
          )
        else
          Card(
            child: Padding(
              padding: const EdgeInsets.all(16),
              child: Column(
                children: [
                  if (_scanning && _controller != null) ...[
                    AspectRatio(
                      aspectRatio: 1,
                      child: ClipRRect(
                        borderRadius: BorderRadius.circular(12),
                        child: MobileScanner(
                          controller: _controller!,
                          onDetect: _onDetect,
                          errorBuilder: (context, error, child) => Center(
                            child: Padding(
                              padding: const EdgeInsets.all(16),
                              child: Text(
                                'Gagal membuka kamera.\n${error.errorDetails?.message ?? error.errorCode.name}\n\nPastikan izin kamera sudah diberikan di Pengaturan.',
                                textAlign: TextAlign.center,
                              ),
                            ),
                          ),
                        ),
                      ),
                    ),
                    const SizedBox(height: 12),
                    Row(
                      mainAxisAlignment: MainAxisAlignment.center,
                      children: [
                        OutlinedButton.icon(
                          onPressed: () => _controller?.switchCamera(),
                          icon: const Icon(Icons.cameraswitch_outlined),
                          label: const Text('Ganti Kamera'),
                        ),
                        const SizedBox(width: 10),
                        OutlinedButton.icon(
                          onPressed: () async {
                            await _controller?.toggleTorch();
                            setState(() => _torchOn = !_torchOn);
                          },
                          icon: Icon(_torchOn ? Icons.flash_on : Icons.flash_off),
                          label: Text(_torchOn ? 'Matikan Flash' : 'Flash'),
                        ),
                      ],
                    ),
                    Row(
                      children: [
                        const Text('Zoom'),
                        Expanded(
                          child: Slider(
                            value: _zoom,
                            onChanged: (v) {
                              setState(() => _zoom = v);
                              _controller?.setZoomScale(v);
                            },
                          ),
                        ),
                      ],
                    ),
                    TextButton(onPressed: _stopScan, child: const Text('Hentikan scan')),
                  ] else ...[
                    Container(
                      height: 200,
                      alignment: Alignment.center,
                      decoration: BoxDecoration(
                        color: AppColors.brandSoft,
                        borderRadius: BorderRadius.circular(12),
                      ),
                      child: const Icon(Icons.qr_code_scanner,
                          size: 80, color: AppColors.brand),
                    ),
                    const SizedBox(height: 16),
                    FilledButton(onPressed: _startScan, child: const Text('Mulai scan QR')),
                  ],
                  if (_error != null) ...[
                    const SizedBox(height: 10),
                    Text(_error!, style: const TextStyle(color: AppColors.danger)),
                  ],
                  const SizedBox(height: 10),
                  const Text(
                    'Arahkan kamera ke kode QR absen yang ditampilkan admin/lokasi absen.',
                    textAlign: TextAlign.center,
                    style: TextStyle(fontSize: 12, color: AppColors.inkSoft),
                  ),
                ],
              ),
            ),
          ),
      ],
    );
  }
}
