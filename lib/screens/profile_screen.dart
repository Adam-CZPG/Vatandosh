import 'package:flutter/material.dart';

import '../data/mock_data.dart';
import '../theme.dart';
import '../widgets/common.dart';

/// 2-ekran: profil (LinkedIn kabi ish tajribasi, ta'lim, ko'nikmalar).
class ProfileScreen extends StatelessWidget {
  final Member member;
  const ProfileScreen({super.key, this.member = currentUser});

  bool get _isMe => identical(member, currentUser);

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: Text(_isMe ? 'Profil' : member.name)),
      body: ListView(
        children: [
          _Header(member: member, isMe: _isMe),
          const SizedBox(height: 10),
          if (member.experience.isNotEmpty)
            Section(
              title: 'Ish tajribasi',
              child: Column(
                children: [
                  for (final e in member.experience)
                    Padding(
                      padding: const EdgeInsets.only(bottom: 14),
                      child: Row(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          const AvatarPlaceholder(size: 40, square: true, color: AppColors.primarySoft),
                          const SizedBox(width: 12),
                          Expanded(
                            child: Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                Text(e.title, style: const TextStyle(fontWeight: FontWeight.w700)),
                                Text(e.company, style: const TextStyle(fontSize: 13, color: Color(0xFF33444E))),
                                Text(e.period, style: const TextStyle(fontSize: 12, color: AppColors.textSubtle)),
                              ],
                            ),
                          ),
                        ],
                      ),
                    ),
                ],
              ),
            ),
          if (member.education.isNotEmpty) ...[
            const SizedBox(height: 10),
            Section(title: 'Ta\'lim', child: Text(member.education)),
          ],
          const SizedBox(height: 10),
          Section(
            title: 'Ko\'nikmalar va tillar',
            child: Wrap(
              spacing: 6,
              runSpacing: 6,
              children: [
                for (final s in member.skills)
                  Pill(s, background: AppColors.chip, foreground: AppColors.text),
              ],
            ),
          ),
          const SizedBox(height: 20),
        ],
      ),
    );
  }
}

class _Header extends StatelessWidget {
  final Member member;
  final bool isMe;
  const _Header({required this.member, required this.isMe});

  @override
  Widget build(BuildContext context) {
    return Container(
      color: AppColors.surface,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Stack(
            clipBehavior: Clip.none,
            children: [
              Container(height: 64, color: AppColors.primary),
              Positioned(
                left: 20,
                top: 24,
                child: Container(
                  decoration: BoxDecoration(
                    shape: BoxShape.circle,
                    border: Border.all(color: Colors.white, width: 4),
                  ),
                  child: const AvatarPlaceholder(size: 80),
                ),
              ),
            ],
          ),
          Padding(
            padding: const EdgeInsets.fromLTRB(20, 8, 20, 18),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Align(
                  alignment: Alignment.centerRight,
                  child: isMe
                      ? OutlinedButton(
                          style: OutlinedButton.styleFrom(minimumSize: const Size(0, 40)),
                          onPressed: () {},
                          child: const Text('Tahrirlash'),
                        )
                      : FilledButton(
                          style: FilledButton.styleFrom(minimumSize: const Size(0, 40)),
                          onPressed: () {},
                          child: const Text('Bog\'lanish'),
                        ),
                ),
                const SizedBox(height: 12),
                Row(
                  children: [
                    Flexible(
                      child: Text(member.name,
                          style: const TextStyle(fontSize: 20, fontWeight: FontWeight.w800)),
                    ),
                    if (member.verified) ...[
                      const SizedBox(width: 6),
                      const VerifiedMark(),
                    ],
                  ],
                ),
                const SizedBox(height: 6),
                Text(member.headline, style: const TextStyle(fontSize: 14, color: Color(0xFF33444E))),
                const SizedBox(height: 4),
                Text('${member.location} · asli ${member.origin}dan',
                    style: const TextStyle(fontSize: 13, color: AppColors.textSubtle)),
                if (member.badges.isNotEmpty) ...[
                  const SizedBox(height: 10),
                  Wrap(
                    spacing: 6,
                    runSpacing: 6,
                    children: [for (final b in member.badges) Pill.badge(b)],
                  ),
                ],
              ],
            ),
          ),
        ],
      ),
    );
  }
}
