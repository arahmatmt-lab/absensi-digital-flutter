import 'package:flutter/material.dart';
import '../services/api_service.dart';
import '../services/session_store.dart';
import '../theme.dart';

class LoginScreen extends StatefulWidget {
  const LoginScreen({super.key});
  @override
  State<LoginScreen> createState() => _LoginScreenState();
}

class _LoginScreenState extends State<LoginScreen> {
  final _formKey = GlobalKey<FormState>();
  final _nama = TextEditingController();
  final _username = TextEditingController();
  final _password = TextEditingController();
  bool _register = false;
  bool _loading = false;
  bool _hidePass = true;
  String? _msg;
  bool _msgError = true;

  @override
  void dispose() {
    _nama.dispose();
    _username.dispose();
    _password.dispose();
    super.dispose();
  }

  void _toggle() => setState(() {
        _register = !_register;
        _msg = null;
        _formKey.currentState?.reset();
      });

  Future<void> _submit() async {
    if (!_formKey.currentState!.validate()) return;
    setState(() {
      _loading = true;
      _msg = null;
    });

    final username = _username.text.trim();
    final password = _password.text;

    if (!_register) {
      final res = await ApiService.get(
          {'action': 'login', 'username': username, 'password': password});
      if (!mounted) return;
      setState(() => _loading = false);
      if (res['success'] != true) {
        setState(() {
          _msg = '${res['message'] ?? 'Login gagal.'}';
          _msgError = true;
        });
        return;
      }
      await SessionStore.save(Session(
        username: '${res['username']}',
        role: '${res['role']}',
        nama: '${res['nama']}',
      ));
    } else {
      final nama = _nama.text.trim();
      final res = await ApiService.post({
        'action': 'addUser',
        'nama': nama,
        'username': username,
        'password': password,
        'role': 'user', // register selalu sebagai user
      });
      if (!mounted) return;
      setState(() => _loading = false);
      if (res['success'] != true) {
        setState(() {
          _msg = '${res['message'] ?? 'Gagal membuat akun.'}';
          _msgError = true;
        });
        return;
      }
      await SessionStore.save(Session(username: username, role: 'user', nama: nama));
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: SafeArea(
        child: Center(
          child: SingleChildScrollView(
            padding: const EdgeInsets.all(20),
            child: ConstrainedBox(
              constraints: const BoxConstraints(maxWidth: 420),
              child: Card(
                child: Padding(
                  padding: const EdgeInsets.all(24),
                  child: Form(
                    key: _formKey,
                    child: Column(
                      mainAxisSize: MainAxisSize.min,
                      crossAxisAlignment: CrossAxisAlignment.stretch,
                      children: [
                        Row(
                          mainAxisAlignment: MainAxisAlignment.center,
                          children: [
                            Image.asset('assets/img/logo.png', width: 56, height: 56),
                            const SizedBox(width: 12),
                            const Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                Text('Absensi Digital',
                                    style: TextStyle(
                                        fontSize: 20, fontWeight: FontWeight.w700)),
                                Text('KKN Batang Kabung Gantiang',
                                    style: TextStyle(
                                        fontSize: 12, color: AppColors.inkSoft)),
                              ],
                            ),
                          ],
                        ),
                        const SizedBox(height: 16),
                        Text(
                          _register
                              ? 'Buat akun baru untuk mulai absen'
                              : 'Masuk untuk lanjut ke absensi kamu',
                          textAlign: TextAlign.center,
                          style: const TextStyle(color: AppColors.inkSoft),
                        ),
                        const SizedBox(height: 20),
                        if (_register) ...[
                          TextFormField(
                            controller: _nama,
                            textCapitalization: TextCapitalization.words,
                            decoration: const InputDecoration(labelText: 'Nama lengkap'),
                            validator: (v) =>
                                (v == null || v.trim().isEmpty) ? 'Wajib diisi' : null,
                          ),
                          const SizedBox(height: 12),
                        ],
                        TextFormField(
                          controller: _username,
                          autocorrect: false,
                          autofillHints: const [AutofillHints.username],
                          decoration: const InputDecoration(labelText: 'Username'),
                          validator: (v) =>
                              (v == null || v.trim().isEmpty) ? 'Wajib diisi' : null,
                        ),
                        const SizedBox(height: 12),
                        TextFormField(
                          controller: _password,
                          obscureText: _hidePass,
                          autofillHints: const [AutofillHints.password],
                          decoration: InputDecoration(
                            labelText: 'Password',
                            suffixIcon: IconButton(
                              icon: Icon(_hidePass
                                  ? Icons.visibility_outlined
                                  : Icons.visibility_off_outlined),
                              onPressed: () => setState(() => _hidePass = !_hidePass),
                            ),
                          ),
                          validator: (v) =>
                              (v == null || v.isEmpty) ? 'Wajib diisi' : null,
                          onFieldSubmitted: (_) => _submit(),
                        ),
                        const SizedBox(height: 16),
                        FilledButton(
                          onPressed: _loading ? null : _submit,
                          child: Text(_loading
                              ? (_register ? 'Menyimpan...' : 'Memeriksa...')
                              : (_register ? 'Buat akun' : 'Masuk')),
                        ),
                        if (_msg != null) ...[
                          const SizedBox(height: 12),
                          Text(_msg!,
                              textAlign: TextAlign.center,
                              style: TextStyle(
                                  color: _msgError ? AppColors.danger : AppColors.hadir)),
                        ],
                        const SizedBox(height: 8),
                        TextButton(
                          onPressed: _loading ? null : _toggle,
                          child: Text(_register
                              ? 'Sudah punya akun? Masuk'
                              : 'Belum punya akun? Buat akun'),
                        ),
                      ],
                    ),
                  ),
                ),
              ),
            ),
          ),
        ),
      ),
    );
  }
}
