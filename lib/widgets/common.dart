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
