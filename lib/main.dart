import 'package:flutter/material.dart';
import 'package:supabase_flutter/supabase_flutter.dart';

import 'config.dart';
import 'screens/auth_gate.dart';
import 'theme.dart';

Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized();
  if (AppConfig.isConfigured) {
    await Supabase.initialize(
      url: AppConfig.supabaseUrl,
      anonKey: AppConfig.supabaseAnonKey,
    );
  }
  runApp(const VatandoshApp());
}

class VatandoshApp extends StatelessWidget {
  const VatandoshApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'Vatandosh',
      debugShowCheckedModeBanner: false,
      theme: buildAppTheme(),
      home: AppConfig.isConfigured ? const AuthGate() : const _NotConfigured(),
    );
  }
}

/// Server manzili berilmasdan yig'ilgan versiya uchun.
class _NotConfigured extends StatelessWidget {
  const _NotConfigured();

  @override
  Widget build(BuildContext context) {
    return const Scaffold(
      body: Center(
        child: Padding(
          padding: EdgeInsets.all(32),
          child: Text(
            'Ilova serverga ulanmagan.\n'
            'Yig\'ishda SUPABASE_URL va SUPABASE_ANON_KEY berilishi kerak.',
            textAlign: TextAlign.center,
            style: TextStyle(color: AppColors.textMuted, height: 1.5),
          ),
        ),
      ),
    );
  }
}
