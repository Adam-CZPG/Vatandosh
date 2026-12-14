import 'package:flutter/material.dart';

import '../theme.dart';

/// Kichik rangli belgi (masalan, "Mentorlikka tayyor").
class Pill extends StatelessWidget {
  final String label;
  final Color background;
  final Color foreground;

  const Pill(
    this.label, {
    super.key,
    this.background = AppColors.primarySoft,
    this.foreground = AppColors.primaryDark,
  });

  /// Belgi matniga qarab mos rang tanlaydi.
  factory Pill.badge(String label, {Key? key}) {
    final lower = label.toLowerCase();
    if (lower.contains('mentor')) {
      return Pill(label,
          key: key, background: AppColors.greenSoft, foreground: AppColors.greenText);
    }
    if (lower.contains('konsultatsiya')) {
      return Pill(label,
          key: key, background: AppColors.amberSoft, foreground: AppColors.amberText);
    }
    return Pill(label, key: key);
  }

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 5),
      decoration: BoxDecoration(
        color: background,
        borderRadius: BorderRadius.circular(999),
      ),
      child: Text(
        label,
        style: TextStyle(fontSize: 12, fontWeight: FontWeight.w600, color: foreground),
      ),
    );
  }
}

/// Oq fonli bo'lim (profil, lenta kartalari uchun).
class Section extends StatelessWidget {
  final String? title;
  final Widget child;
  final EdgeInsets padding;

  const Section({
    super.key,
    this.title,
    required this.child,
    this.padding = const EdgeInsets.fromLTRB(20, 16, 20, 16),
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      width: double.infinity,
      color: AppColors.surface,
      padding: padding,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          if (title != null) ...[
            Text(title!, style: const TextStyle(fontSize: 16, fontWeight: FontWeight.w800)),
            const SizedBox(height: 12),
          ],
          child,
        ],
      ),
    );
  }
}

/// Avatar o'rnidagi rangli doira (rasm yuklanmaguncha).
class AvatarPlaceholder extends StatelessWidget {
  final double size;
  final Color color;
  final bool square;

  const AvatarPlaceholder({
    super.key,
    this.size = 44,
    this.color = const Color(0xFFD7E6EB),
    this.square = false,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      width: size,
      height: size,
      decoration: BoxDecoration(
        color: color,
        shape: square ? BoxShape.rectangle : BoxShape.circle,
        borderRadius: square ? BorderRadius.circular(12) : null,
      ),
      child: Icon(Icons.person, color: AppColors.textSubtle, size: size * 0.5),
    );
  }
}

/// Ekran pastida qisqa xabar.
void showSnack(BuildContext context, String text) {
  ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text(text)));
}

/// "Ha / Yo'q" so'rovi.
Future<bool> confirm(BuildContext context, String question) async {
  final res = await showDialog<bool>(
    context: context,
    builder: (ctx) => AlertDialog(
      content: Text(question),
      actions: [
        TextButton(onPressed: () => Navigator.pop(ctx, false), child: const Text('Yo\'q')),
        TextButton(onPressed: () => Navigator.pop(ctx, true), child: const Text('Ha')),
      ],
    ),
  );
  return res ?? false;
}

/// Ro'yxat bo'sh bo'lganda ko'rsatiladigan matn.
class EmptyView extends StatelessWidget {
  final IconData icon;
  final String text;
  const EmptyView({super.key, required this.icon, required this.text});

  @override
  Widget build(BuildContext context) {
    // ListView: RefreshIndicator bo'sh holatda ham ishlashi uchun.
    return ListView(
      padding: const EdgeInsets.all(40),
      children: [
        const SizedBox(height: 60),
        Icon(icon, size: 48, color: AppColors.textSubtle),
        const SizedBox(height: 12),
        Text(text, textAlign: TextAlign.center, style: const TextStyle(color: AppColors.textMuted, height: 1.5)),
      ],
    );
  }
}

/// Xatolik va "Qayta urinish" tugmasi.
class ErrorView extends StatelessWidget {
  final String message;
  final VoidCallback onRetry;
  const ErrorView({super.key, required this.message, required this.onRetry});

  @override
  Widget build(BuildContext context) {
    return ListView(
      padding: const EdgeInsets.all(40),
      children: [
        const SizedBox(height: 60),
        const Icon(Icons.cloud_off, size: 48, color: AppColors.textSubtle),
        const SizedBox(height: 12),
        Text(message, textAlign: TextAlign.center, style: const TextStyle(color: AppColors.textMuted)),
        const SizedBox(height: 16),
        Center(child: TextButton(onPressed: onRetry, child: const Text('Qayta urinish'))),
      ],
    );
  }
}

/// "Tasdiqlangan vatandosh" belgisi.
class VerifiedMark extends StatelessWidget {
  final double size;
  const VerifiedMark({super.key, this.size = 18});

  @override
  Widget build(BuildContext context) {
    return Tooltip(
      message: 'Tasdiqlangan vatandosh',
      child: Icon(Icons.verified, color: AppColors.green, size: size),
    );
  }
}
