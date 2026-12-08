import 'package:flutter/material.dart';
import 'package:flutter_localizations/flutter_localizations.dart';
import 'package:intl/date_symbol_data_local.dart';

import 'screens/admin/admin_shell.dart';
import 'screens/login_screen.dart';
import 'screens/user/user_shell.dart';
import 'services/session_store.dart';
import 'theme.dart';

Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized();
  await initializeDateFormatting('id_ID');
  await SessionStore.load();
  runApp(const AbsensiApp());
}

class AbsensiApp extends StatelessWidget {
  const AbsensiApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'Absensi KKN',
      debugShowCheckedModeBanner: false,
      theme: buildTheme(),
      locale: const Locale('id', 'ID'),
      supportedLocales: const [Locale('id', 'ID'), Locale('en')],
      localizationsDelegates: const [
        GlobalMaterialLocalizations.delegate,
        GlobalWidgetsLocalizations.delegate,
        GlobalCupertinoLocalizations.delegate,
      ],
      // Pengganti requireRole(): halaman ditentukan oleh sesi login.
      home: ValueListenableBuilder<Session?>(
        valueListenable: SessionStore.current,
        builder: (context, session, _) {
          if (session == null) return const LoginScreen();
          return session.role == 'admin' ? const AdminShell() : const UserShell();
        },
      ),
    );
  }
}
