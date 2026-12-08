import 'package:flutter/material.dart';
import '../../widgets/common.dart';
import 'riwayat_screen.dart';
import 'scan_screen.dart';
import 'user_dashboard.dart';

class UserShell extends StatefulWidget {
  const UserShell({super.key});
  @override
  State<UserShell> createState() => _UserShellState();
}

class _UserShellState extends State<UserShell> {
  int _index = 0;

  @override
  Widget build(BuildContext context) {
    // Halaman dibuat ulang setiap pindah tab supaya data selalu segar
    // dan kamera otomatis mati saat meninggalkan tab Scan.
    final pages = <Widget>[
      const UserDashboard(),
      const ScanScreen(),
      const RiwayatScreen(),
    ];
    return Scaffold(
      appBar: const BrandAppBar(),
      body: pages[_index],
      bottomNavigationBar: NavigationBar(
        selectedIndex: _index,
        onDestinationSelected: (i) => setState(() => _index = i),
        destinations: const [
          NavigationDestination(icon: Icon(Icons.grid_view_outlined), label: 'Dashboard'),
          NavigationDestination(icon: Icon(Icons.qr_code_scanner), label: 'Scan'),
          NavigationDestination(icon: Icon(Icons.history), label: 'Riwayat'),
        ],
      ),
    );
  }
}
