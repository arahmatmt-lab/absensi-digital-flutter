import 'package:flutter/material.dart';
import '../services/session_store.dart';
import '../theme.dart';

class BrandAppBar extends StatelessWidget implements PreferredSizeWidget {
  const BrandAppBar({super.key});

  @override
  Size get preferredSize => const Size.fromHeight(64);

  Future<void> _logout(BuildContext context) async {
    final ok = await confirmDialog(context, 'Keluar', 'Yakin ingin keluar dari akun ini?');
    if (ok) await SessionStore.clear();
  }

  @override
  Widget build(BuildContext context) {
    final s = SessionStore.current.value;
    return AppBar(
      toolbarHeight: 64,
      titleSpacing: 16,
      title: Row(
        children: [
          Image.asset('assets/img/logo.png', width: 36, height: 36),
          const SizedBox(width: 10),
          const Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              mainAxisSize: MainAxisSize.min,
              children: [
                Text('Absensi Digital',
                    style: TextStyle(fontSize: 16, fontWeight: FontWeight.w700)),
                Text('KKN Batang Kabung Gantiang',
                    style: TextStyle(fontSize: 11, color: AppColors.inkSoft)),
              ],
            ),
          ),
        ],
      ),
      actions: [
        ConstrainedBox(
          constraints: const BoxConstraints(maxWidth: 90),
          child: Text(s?.nama ?? '',
              overflow: TextOverflow.ellipsis,
              style: const TextStyle(fontSize: 12, color: AppColors.inkSoft)),
        ),
        IconButton(
          tooltip: 'Keluar',
          icon: const Icon(Icons.logout, color: AppColors.danger),
          onPressed: () => _logout(context),
        ),
      ],
      bottom: const PreferredSize(
        preferredSize: Size.fromHeight(1),
        child: Divider(height: 1, color: AppColors.line),
      ),
    );
  }
}

class StatusChip extends StatelessWidget {
  final String status;
  const StatusChip(this.status, {super.key});

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
      decoration: BoxDecoration(
        color: statusSoft(status),
        borderRadius: BorderRadius.circular(20),
      ),
      child: Text(status,
          style: TextStyle(
              color: statusColor(status), fontSize: 12, fontWeight: FontWeight.w600)),
    );
  }
}

class StatTile extends StatelessWidget {
  final String label;
  final String value;
  final Color color;
  final Color bg;
  const StatTile({
    super.key,
    required this.label,
    required this.value,
    this.color = AppColors.brand,
    this.bg = AppColors.brandSoft,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.all(14),
      decoration: BoxDecoration(color: bg, borderRadius: BorderRadius.circular(14)),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(value,
              style: TextStyle(fontSize: 26, fontWeight: FontWeight.w700, color: color)),
          const SizedBox(height: 2),
          Text(label, style: const TextStyle(fontSize: 12, color: AppColors.inkSoft)),
        ],
      ),
    );
  }
}

Future<bool> confirmDialog(BuildContext context, String title, String message,
    {String okText = 'Ya'}) async {
  final r = await showDialog<bool>(
    context: context,
    builder: (ctx) => AlertDialog(
      title: Text(title),
      content: Text(message),
      actions: [
        TextButton(onPressed: () => Navigator.pop(ctx, false), child: const Text('Batal')),
        TextButton(onPressed: () => Navigator.pop(ctx, true), child: Text(okText)),
      ],
    ),
  );
  return r ?? false;
}

void showSnack(BuildContext context, String message, {bool error = false}) {
  ScaffoldMessenger.of(context)
    ..hideCurrentSnackBar()
    ..showSnackBar(SnackBar(
      content: Text(message),
      backgroundColor: error ? AppColors.danger : AppColors.brandDark,
      behavior: SnackBarBehavior.floating,
    ));
}

class EmptyState extends StatelessWidget {
  final String text;
  const EmptyState(this.text, {super.key});

  @override
  Widget build(BuildContext context) => Padding(
        padding: const EdgeInsets.all(32),
        child: Center(
          child: Text(text, style: const TextStyle(color: AppColors.inkSoft)),
        ),
      );
}
