import 'dart:async';

import 'package:flutter/material.dart';

import '../data/models.dart';
import '../data/repo.dart';
import '../theme.dart';
import '../widgets/common.dart';
import 'profile_screen.dart';

/// Mutaxassislar qidiruvi: ism, kasb, mamlakat, shahar, viloyat bo'yicha.
class SearchScreen extends StatefulWidget {
  const SearchScreen({super.key});

  @override
  State<SearchScreen> createState() => _SearchScreenState();
}

class _SearchScreenState extends State<SearchScreen> {
  String _query = '';
  bool _mentorsOnly = false;
  Timer? _debounce;
  late Future<List<Profile>> _future = Repo.searchProfiles('');

  void _search() {
    setState(() => _future = Repo.searchProfiles(_query, mentorsOnly: _mentorsOnly));
  }

  void _onChanged(String v) {
    _query = v;
    _debounce?.cancel();
    _debounce = Timer(const Duration(milliseconds: 400), _search);
  }

  @override
  void dispose() {
    _debounce?.cancel();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('Mutaxassislar')),
      body: Column(
        children: [
          Padding(
            padding: const EdgeInsets.fromLTRB(16, 12, 16, 4),
            child: TextField(
              onChanged: _onChanged,
              decoration: InputDecoration(
                hintText: 'Ism, kasb, mamlakat yoki shahar',
                prefixIcon: const Icon(Icons.search),
                filled: true,
                fillColor: AppColors.surface,
                border: OutlineInputBorder(
                  borderRadius: BorderRadius.circular(12),
                  borderSide: BorderSide.none,
                ),
              ),
            ),
          ),
          Padding(
            padding: const EdgeInsets.symmetric(horizontal: 16),
            child: Align(
              alignment: Alignment.centerLeft,
              child: FilterChip(
                label: const Text('Mentorlikka tayyor'),
                selected: _mentorsOnly,
                onSelected: (v) {
                  _mentorsOnly = v;
                  _search();
                },
              ),
            ),
          ),
          Expanded(
            child: FutureBuilder<List<Profile>>(
              future: _future,
              builder: (context, snap) {
                if (snap.connectionState != ConnectionState.done) {
                  return const Center(child: CircularProgressIndicator());
                }
                if (snap.hasError) {
                  return ErrorView(message: friendlyError(snap.error!), onRetry: _search);
                }
                final list = snap.data!;
                if (list.isEmpty) {
                  return const EmptyView(icon: Icons.person_search, text: 'Hech kim topilmadi.');
                }
                return ListView.separated(
                  padding: const EdgeInsets.all(16),
                  itemCount: list.length + 1,
                  separatorBuilder: (_, __) => const SizedBox(height: 10),
                  itemBuilder: (context, i) {
                    if (i == 0) {
                      return Text('${list.length} ta natija',
                          style: const TextStyle(
                              fontSize: 13, fontWeight: FontWeight.w600, color: AppColors.textMuted));
                    }
                    return _MemberCard(profile: list[i - 1]);
                  },
                );
              },
            ),
          ),
        ],
      ),
    );
  }
}

class _MemberCard extends StatelessWidget {
  final Profile profile;
  const _MemberCard({required this.profile});

  @override
  Widget build(BuildContext context) {
    final p = profile;
    return Material(
      color: AppColors.surface,
      borderRadius: BorderRadius.circular(14),
      child: InkWell(
        borderRadius: BorderRadius.circular(14),
        onTap: () => Navigator.of(context)
            .push(MaterialPageRoute(builder: (_) => ProfileScreen(profileId: p.id))),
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
                        child: Text(p.displayName,
                            style: const TextStyle(fontSize: 15, fontWeight: FontWeight.w700)),
                      ),
                      if (p.isVerified) ...[
                        const SizedBox(width: 4),
                        const VerifiedMark(size: 16),
                      ],
                    ]),
                    if (p.headline.isNotEmpty)
                      Text(p.headline, style: const TextStyle(fontSize: 13, color: Color(0xFF33444E))),
                    if (p.location.isNotEmpty)
                      Text(p.location, style: const TextStyle(fontSize: 12, color: AppColors.textSubtle)),
                    if (p.badges.isNotEmpty) ...[
                      const SizedBox(height: 6),
                      Pill.badge(p.badges.first),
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
