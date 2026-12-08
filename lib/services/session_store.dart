import 'package:flutter/foundation.dart';
import 'package:shared_preferences/shared_preferences.dart';

class Session {
  final String username;
  final String role;
  final String nama;
  const Session({required this.username, required this.role, required this.nama});
}

/// Pengganti sessionStorage di web. Disimpan permanen di perangkat
/// sampai pengguna menekan "Keluar".
class SessionStore {
  static final ValueNotifier<Session?> current = ValueNotifier<Session?>(null);

  static Future<void> load() async {
    final p = await SharedPreferences.getInstance();
    final u = p.getString('username');
    final r = p.getString('role');
    final n = p.getString('nama');
    if (u != null && r != null && n != null) {
      current.value = Session(username: u, role: r, nama: n);
    }
  }

  static Future<void> save(Session s) async {
    final p = await SharedPreferences.getInstance();
    await p.setString('username', s.username);
    await p.setString('role', s.role);
    await p.setString('nama', s.nama);
    current.value = s;
  }

  static Future<void> clear() async {
    final p = await SharedPreferences.getInstance();
    await p.remove('username');
    await p.remove('role');
    await p.remove('nama');
    current.value = null;
  }
}
