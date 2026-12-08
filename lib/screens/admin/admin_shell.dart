import 'package:flutter/material.dart';
import '../../widgets/common.dart';
import 'admin_anggota.dart';
import 'admin_dashboard.dart';
import 'admin_rapat.dart';
import 'admin_tambah_akun.dart';

class AdminShell extends StatefulWidget {
  const AdminShell({super.key});
  @override
  State<AdminShell> createState() => _AdminShellState();
}

class _AdminShellState extends State<AdminShell> {
  int _index = 0;

  @override
  Widget build(BuildContext context) {
    final pages = <Widget>[
      const AdminDashboard(),
      const AdminRapat(),
      const AdminAnggota(),
      const AdminTambahAkun(),
    ];
    return Scaffold(
      appBar: const BrandAppBar(),
      body: pages[_index],
      bottomNavigationBar: NavigationBar(
        selectedIndex: _index,
        onDestinationSelected: (i) => setState(() => _index = i),
        destinations: const [
          NavigationDestination(icon: Icon(Icons.dashboard_outlined), label: 'Dashboard'),
          NavigationDestination(icon: Icon(Icons.event_note_outlined), label: 'Rapat'),
          NavigationDestination(icon: Icon(Icons.groups_outlined), label: 'Anggota'),
          NavigationDestination(icon: Icon(Icons.person_add_alt_outlined), label: 'Tambah'),
        ],
      ),
    );
  }
}
