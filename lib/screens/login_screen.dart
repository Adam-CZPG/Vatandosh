import 'package:flutter/material.dart';

import '../theme.dart';
import 'home_shell.dart';

/// 1-ekran: kirish (avtorizatsiya).
/// Hozircha tugmalar to'g'ridan-to'g'ri ilovaga o'tkazadi;
/// haqiqiy kirish (OneID, telefon, Google, Apple) backend tanlangach ulanadi.
class LoginScreen extends StatelessWidget {
  const LoginScreen({super.key});

  void _enter(BuildContext context) {
    Navigator.of(context).pushReplacement(
      MaterialPageRoute(builder: (_) => const HomeShell()),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: SingleChildScrollView(
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            Container(
              color: AppColors.primary,
              padding: EdgeInsets.fromLTRB(
                  28, MediaQuery.of(context).padding.top + 40, 28, 32),
              child: const Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Row(
                    children: [
                      CircleAvatar(
                        radius: 24,
                        backgroundColor: Colors.white,
                        child: Icon(Icons.public, color: AppColors.primary, size: 28),
                      ),
                      SizedBox(width: 12),
                      Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text('Vatandosh',
                              style: TextStyle(
                                  color: Colors.white,
                                  fontSize: 20,
                                  fontWeight: FontWeight.w800)),
                          Text('«Vatandoshlar» jamoat fondi',
                              style: TextStyle(color: Color(0xFFCDE7EE), fontSize: 13)),
                        ],
                      ),
                    ],
                  ),
                  SizedBox(height: 20),
                  Text(
                    'Dunyodagi o\'zbek mutaxassislari — bitta tarmoqda',
                    style: TextStyle(
                        color: Colors.white,
                        fontSize: 28,
                        height: 1.15,
                        fontWeight: FontWeight.w800),
                  ),
                  SizedBox(height: 12),
                  Text(
                    'Tajribangizni ko\'rsating, hamkasblar toping va Vatan '
                    'rivojiga hissa qo\'shing.',
                    style: TextStyle(color: Color(0xFFDCEFF4), fontSize: 15, height: 1.5),
                  ),
                ],
              ),
            ),
            Padding(
              padding: const EdgeInsets.all(28),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  const Text(
                    'KIRISH USULINI TANLANG',
                    style: TextStyle(
                        fontSize: 13,
                        fontWeight: FontWeight.w700,
                        color: AppColors.textMuted,
                        letterSpacing: 0.6),
                  ),
                  const SizedBox(height: 14),
                  FilledButton.icon(
                    onPressed: () => _enter(context),
                    icon: const Icon(Icons.lock_outline),
                    label: const Text('OneID orqali kirish'),
                  ),
                  const SizedBox(height: 12),
                  OutlinedButton.icon(
                    onPressed: () => _enter(context),
                    icon: const Icon(Icons.phone_iphone),
                    label: const Text('Telefon raqam (xorijiy ham)'),
                  ),
                  const SizedBox(height: 12),
                  Row(
                    children: [
                      Expanded(
                        child: OutlinedButton(
                          onPressed: () => _enter(context),
                          child: const Text('Google'),
                        ),
                      ),
                      const SizedBox(width: 12),
                      Expanded(
                        child: OutlinedButton(
                          onPressed: () => _enter(context),
                          child: const Text('Apple'),
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: 20),
                  Container(
                    padding: const EdgeInsets.all(16),
                    decoration: BoxDecoration(
                      color: AppColors.greenSoft,
                      borderRadius: BorderRadius.circular(14),
                    ),
                    child: const Row(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Icon(Icons.verified_user_outlined, color: AppColors.green),
                        SizedBox(width: 12),
                        Expanded(
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Text('Tasdiqlangan profil',
                                  style: TextStyle(
                                      fontWeight: FontWeight.w700,
                                      color: AppColors.greenText)),
                              SizedBox(height: 4),
                              Text(
                                'Hujjat yoki elchixona orqali tasdiqlangan foydalanuvchilar '
                                '«Tasdiqlangan vatandosh» belgisini oladi.',
                                style: TextStyle(
                                    fontSize: 13, height: 1.45, color: Color(0xFF2B4A36)),
                              ),
                            ],
                          ),
                        ),
                      ],
                    ),
                  ),
                  const SizedBox(height: 24),
                  const Text(
                    'Davom etish orqali Foydalanish shartlari va Maxfiylik siyosatiga '
                    'rozilik bildirasiz.',
                    textAlign: TextAlign.center,
                    style: TextStyle(fontSize: 12, height: 1.5, color: AppColors.textSubtle),
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }
}
