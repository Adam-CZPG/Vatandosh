import 'package:flutter/material.dart';

import '../data/mock_data.dart';
import '../theme.dart';
import '../widgets/common.dart';
import 'profile_screen.dart';

/// 4-ekran: mutaxassislar qidiruvi (soha, ko'nikma, ism, mamlakat bo'yicha).
class SearchScreen extends StatefulWidget {
  const SearchScreen({super.key});

  @override
  State<SearchScreen> createState() => _SearchScreenState();
}

class _SearchScreenState extends State<SearchScreen> {
  String _query = '';
  bool _mentorsOnly = false;

  List<Member> get _results {
    final q = _query.trim().toLowerCase();
    return members.where((m) {
      if (_mentorsOnly && !m.badges.any((b) => b.toLowerCase().contains('mentor'))) {
        return false;
      }
      if (q.isEmpty) return true;
      final haystack = [m.name, m.headline, m.location, m.origin, ...m.skills]
          .join(' ')
          .toLowerCase();
      return haystack.contains(q);
    }).toList();
  }

  @override
  Widget build(BuildContext context) {
    final results = _results;
    return Scaffold(
      appBar: AppBar(title: const Text('Mutaxassislar')),
      body: ListView(
        padding: const EdgeInsets.all(16),
        children: [
          TextField(
            onChanged: (v) => setState(() => _query = v),
            decoration: InputDecoration(
              hintText: 'Soha, ko\'nikma yoki ism',
              prefixIcon: const Icon(Icons.search),
              filled: true,
              fillColor: AppColors.surface,
              border: OutlineInputBorder(
                borderRadius: BorderRadius.circular(12),
                borderSide: BorderSide.none,
              ),
            ),
          ),
          const SizedBox(height: 12),
          Wrap(
            spacing: 8,
            children: [
              FilterChip(
                label: const Text('Mentorlikka tayyor'),
                selected: _mentorsOnly,
                onSelected: (v) => setState(() => _mentorsOnly = v),
              ),
            ],
          ),
          const SizedBox(height: 12),
          Text('${results.length} ta natija',
              style: const TextStyle(fontSize: 13, fontWeight: FontWeight.w600, color: AppColors.textMuted)),
          const SizedBox(height: 8),
          for (final m in results) ...[
            _MemberCard(member: m),
            const SizedBox(height: 10),
          ],
        ],
      ),
    );
  }
}

class _MemberCard extends StatelessWidget {
  final Member member;
  const _MemberCard({required this.member});

  @override
  Widget build(BuildContext context) {
    return Material(
      color: AppColors.surface,
      borderRadius: BorderRadius.circular(14),
      child: InkWell(
        borderRadius: BorderRadius.circular(14),
        onTap: () => Navigator.of(context).push(
          MaterialPageRoute(builder: (_) => ProfileScreen(member: member)),
        ),
        child: Padding(
          padding: const EdgeInsets.all(14),
          child: Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              const AvatarPlaceholder(size: 52),
              const SizedBox(width: 12),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Row(children: [
                      Flexible(
                        child: Text(member.name,
                            style: const TextStyle(fontSize: 15, fontWeight: FontWeight.w700)),
                      ),
                      if (member.verified) ...[
                        const SizedBox(width: 4),
                        const VerifiedMark(size: 16),
                      ],
                    ]),
                    const SizedBox(height: 2),
                    Text('${member.headline} · ${member.location}',
                        style: const TextStyle(fontSize: 13, color: Color(0xFF33444E))),
                    const SizedBox(height: 2),
                    Text('${member.years} yil tajriba · ${member.skills.take(2).join(', ')}',
                        style: const TextStyle(fontSize: 12, color: AppColors.textSubtle)),
                    if (member.badges.isNotEmpty) ...[
                      const SizedBox(height: 6),
                      Pill.badge(member.badges.first),
                    ],
                  ],
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
