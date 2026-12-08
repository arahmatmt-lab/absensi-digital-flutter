import 'package:flutter/material.dart';

import '../../services/api_service.dart';
import '../../widgets/common.dart';

class AdminTambahAkun extends StatefulWidget {
  const AdminTambahAkun({super.key});
  @override
  State<AdminTambahAkun> createState() => _AdminTambahAkunState();
}

class _AdminTambahAkunState extends State<AdminTambahAkun> {
  final _formKey = GlobalKey<FormState>();
  final _nama = TextEditingController();
  final _username = TextEditingController();
  final _password = TextEditingController();
  String _role = 'user';
  bool _loading = false;

  @override
  void dispose() {
    _nama.dispose();
    _username.dispose();
    _password.dispose();
    super.dispose();
  }

  Future<void> _submit() async {
    if (!_formKey.currentState!.validate()) return;
    setState(() => _loading = true);
    final res = await ApiService.post({
      'action': 'addUser',
      'nama': _nama.text.trim(),
      'username': _username.text.trim(),
      'password': _password.text,
      'role': _role,
    });
    if (!mounted) return;
    setState(() => _loading = false);
    if (res['success'] != true) {
      showSnack(context, '${res['message'] ?? 'Gagal menambah akun.'}', error: true);
      return;
    }
    showSnack(context, 'Akun berhasil ditambahkan.');
    _formKey.currentState!.reset();
    _nama.clear();
    _username.clear();
    _password.clear();
    setState(() => _role = 'user');
  }

  String? _req(String? v) => (v == null || v.trim().isEmpty) ? 'Wajib diisi' : null;

  @override
  Widget build(BuildContext context) {
    return ListView(
      padding: const EdgeInsets.all(16),
      children: [
        const Text('Tambah Akun',
            style: TextStyle(fontSize: 22, fontWeight: FontWeight.w700)),
        const SizedBox(height: 16),
        Form(
          key: _formKey,
          child: Column(
            children: [
              TextFormField(
                controller: _nama,
                textCapitalization: TextCapitalization.words,
                decoration: const InputDecoration(labelText: 'Nama lengkap'),
                validator: _req,
              ),
              const SizedBox(height: 12),
              TextFormField(
                controller: _username,
                autocorrect: false,
                decoration: const InputDecoration(labelText: 'Username'),
                validator: _req,
              ),
              const SizedBox(height: 12),
              TextFormField(
                controller: _password,
                obscureText: true,
                decoration: const InputDecoration(labelText: 'Password'),
                validator: (v) => (v == null || v.isEmpty) ? 'Wajib diisi' : null,
              ),
              const SizedBox(height: 12),
              DropdownButtonFormField<String>(
                value: _role,
                decoration: const InputDecoration(labelText: 'Role'),
                items: const [
                  DropdownMenuItem(value: 'user', child: Text('User')),
                  DropdownMenuItem(value: 'admin', child: Text('Admin')),
                ],
                onChanged: (v) => setState(() => _role = v ?? 'user'),
              ),
              const SizedBox(height: 20),
              FilledButton(
                onPressed: _loading ? null : _submit,
                child: Text(_loading ? 'Menyimpan...' : 'Tambah akun'),
              ),
            ],
          ),
        ),
      ],
    );
  }
}
