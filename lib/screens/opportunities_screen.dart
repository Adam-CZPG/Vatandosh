import 'package:flutter/material.dart';

import '../data/mock_data.dart';
import '../theme.dart';
import '../widgets/common.dart';

/// 5-ekran: Vatan uchun imkoniyatlar (ish o'rinlari, mentorlik, loyihalar).
class OpportunitiesScreen extends StatelessWidget {
  const OpportunitiesScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('Vatan uchun imkoniyatlar')),
      body: ListView.separated(
        padding: const EdgeInsets.all(16),
        itemCount: opportunities.length,
        separatorBuilder: (_, __) => const SizedBox(height: 10),
        itemBuilder: (context, i) {
          final o = opportunities[i];
          return Container(
            padding: const EdgeInsets.all(16),
            decoration: BoxDecoration(
              color: AppColors.surface,
              borderRadius: BorderRadius.circular(14),
            ),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                Row(
                  children: [
                    Pill(o.kind),
                    const Spacer(),
                    Text(o.note, style: const TextStyle(fontSize: 12, color: AppColors.textSubtle)),
                  ],
                ),
                const SizedBox(height: 10),
                Text(o.title, style: const TextStyle(fontSize: 16, fontWeight: FontWeight.w700)),
                const SizedBox(height: 4),
                Text(o.org, style: const TextStyle(fontSize: 13, color: Color(0xFF33444E))),
                const SizedBox(height: 12),
                i == 0
                    ? FilledButton(onPressed: () {}, child: Text(o.action))
                    : OutlinedButton(
                        style: OutlinedButton.styleFrom(
                          foregroundColor: AppColors.primary,
                          side: const BorderSide(color: AppColors.primary, width: 1.5),
                        ),
                        onPressed: () {},
                        child: Text(o.action),
                      ),
              ],
            ),
          );
        },
      ),
    );
  }
}
