import 'package:flutter/material.dart';

import '../data/models.dart';
import '../data/repo.dart';
import '../theme.dart';
import '../widgets/common.dart';
import 'forms.dart';

/// Profil: ish tajribasi, ta'lim, ko'nikmalar.
/// O'z profilida tahrirlash, qo'shish va o'chirish mumkin.
class ProfileScreen extends StatefulWidget {
  /// Bo'sh bo'lsa — o'z profilim.
  final String? profileId;
  const ProfileScreen({super.key, this.profileId});

  @override
  State<ProfileScreen> createState() => _ProfileScreenState();
}

class _ProfileData {
  final Profile profile;
  final List<Experience> experiences;
  final List<Education> educations;
  const _ProfileData(this.profile, this.experiences, this.educations);
}

class _ProfileScreenState extends State<ProfileScreen> {
  late Future<_ProfileData> _future = _load();

  String get _id => widget.profileId ?? Repo.currentUserId ?? '';
  bool get _isMe => _id == Repo.currentUserId;

  Future<_ProfileData> _load() async {
    final results = await Future.wait([
      Repo.profile(_id),
      Repo.experiences(_id),
      Repo.educations(_id),
    ]);
    return _ProfileData(
      results[0] as Profile,
      results[1] as List<Experience>,
      results[2] as List<Education>,
    );
  }

  Future<void> _reload() async {
    setState(() => _future = _load());
    await _future;
  }

  Future<void> _run(Future<void> Function() action) async {
    try {
      await action();
      await _reload();
    } catch (e) {
      if (mounted) showSnack(context, friendlyError(e));
    }
  }

  Future<void> _editProfile(Profile p) async {
    final saved = await Navigator.of(context).push<bool>(
      MaterialPageRoute(builder: (_) => EditProfileScreen(profile: p)),
    );
    if (saved == true) await _reload();
  }

  Future<void> _addExperience() async {
    final data = await Navigator.of(context).push<Map<String, dynamic>>(
      MaterialPageRoute(builder: (_) => const ExperienceForm()),
    );
    if (data != null) await _run(() => Repo.addExperience(data));
  }

  Future<void> _addEducation() async {
    final data = await Navigator.of(context).push<Map<String, dynamic>>(
      MaterialPageRoute(builder: (_) => const EducationForm()),
    );
    if (data != null) await _run(() => Repo.addEducation(data));
  }

  Future<void> _deleteExperience(Experience e) async {
    if (await confirm(context, '«${e.title}» o\'chirilsinmi?')) {
      await _run(() => Repo.deleteExperience(e.id));
    }
  }

  Future<void> _deleteEducation(Education e) async {
    if (await confirm(context, '«${e.school}» o\'chirilsinmi?')) {
      await _run(() => Repo.deleteEducation(e.id));
    }
  }

  Future<void> _signOut() async {
    if (await confirm(context, 'Hisobdan chiqasizmi?')) {
      await Repo.signOut();
      if (mounted && !_isMe) Navigator.of(context).popUntil((r) => r.isFirst);
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: Text(_isMe ? 'Profil' : 'A\'zo profili'),
        actions: [
          if (_isMe && widget.profileId == null)
            IconButton(tooltip: 'Chiqish', onPressed: _signOut, icon: const Icon(Icons.logout)),
        ],
      ),
      body: RefreshIndicator(
        onRefresh: _reload,
        child: FutureBuilder<_ProfileData>(
          future: _future,
          builder: (context, snap) {
            if (snap.connectionState != ConnectionState.done) {
              return const Center(child: CircularProgressIndicator());
            }
            if (snap.hasError) {
              return ErrorView(message: friendlyError(snap.error!), onRetry: _reload);
            }
            final d = snap.data!;
            final p = d.profile;
            return ListView(
              children: [
                _Header(profile: p, isMe: _isMe, onEdit: () => _editProfile(p)),
                if (_isMe && p.isEmpty)
                  Container(
                    margin: const EdgeInsets.all(16),
                    padding: const EdgeInsets.all(16),
                    decoration: BoxDecoration(
                      color: AppColors.amberSoft,
                      borderRadius: BorderRadius.circular(14),
                    ),
                    child: const Text(
                      'Profilingizni to\'ldiring: kasbingiz, mamlakatingiz va tajribangizni '
                      'kiriting — shunda boshqa vatandoshlar sizni qidiruvda topadi.',
                      style: TextStyle(color: AppColors.amberText, height: 1.45),
                    ),
                  ),
                if (p.about.isNotEmpty) ...[
                  const SizedBox(height: 10),
                  Section(title: 'Men haqimda', child: Text(p.about, style: const TextStyle(height: 1.5))),
                ],
                const SizedBox(height: 10),
                Section(
                  title: 'Ish tajribasi',
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.stretch,
                    children: [
                      if (d.experiences.isEmpty)
                        const Text('Hali kiritilmagan.', style: TextStyle(color: AppColors.textSubtle)),
                      for (final e in d.experiences)
                        _Item(
                          title: e.title,
                          subtitle: [e.company, e.location].where((s) => s.isNotEmpty).join(' · '),
                          meta: e.period,
                          onDelete: _isMe ? () => _deleteExperience(e) : null,
                        ),
                      if (_isMe)
                        Align(
                          alignment: Alignment.centerLeft,
                          child: TextButton.icon(
                            onPressed: _addExperience,
                            icon: const Icon(Icons.add),
                            label: const Text('Tajriba qo\'shish'),
                          ),
                        ),
                    ],
                  ),
                ),
                const SizedBox(height: 10),
                Section(
                  title: 'Ta\'lim',
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.stretch,
                    children: [
                      if (d.educations.isEmpty)
                        const Text('Hali kiritilmagan.', style: TextStyle(color: AppColors.textSubtle)),
                      for (final e in d.educations)
                        _Item(
                          title: e.school,
                          subtitle: e.subtitle,
                          meta: '',
                          onDelete: _isMe ? () => _deleteEducation(e) : null,
                        ),
                      if (_isMe)
                        Align(
                          alignment: Alignment.centerLeft,
                          child: TextButton.icon(
                            onPressed: _addEducation,
                            icon: const Icon(Icons.add),
                            label: const Text('Ta\'lim qo\'shish'),
                          ),
                        ),
                    ],
                  ),
                ),
                if (p.skills.isNotEmpty || p.languages.isNotEmpty) ...[
                  const SizedBox(height: 10),
                  Section(
                    title: 'Ko\'nikmalar va tillar',
                    child: Wrap(
                      spacing: 6,
                      runSpacing: 6,
                      children: [
                        for (final s in [...p.skills, ...p.languages])
                          Pill(s, background: AppColors.chip, foreground: AppColors.text),
                      ],
                    ),
                  ),
                ],
                const SizedBox(height: 24),
              ],
            );
          },
        ),
      ),
    );
  }
}

class _Item extends StatelessWidget {
  final String title;
  final String subtitle;
  final String meta;
  final VoidCallback? onDelete;
  const _Item({required this.title, required this.subtitle, required this.meta, this.onDelete});

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 12),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const AvatarPlaceholder(size: 40, square: true, color: AppColors.primarySoft),
          const SizedBox(width: 12),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(title, style: const TextStyle(fontWeight: FontWeight.w700)),
                if (subtitle.isNotEmpty)
                  Text(subtitle, style: const TextStyle(fontSize: 13, color: Color(0xFF33444E))),
                if (meta.isNotEmpty)
                  Text(meta, style: const TextStyle(fontSize: 12, color: AppColors.textSubtle)),
              ],
            ),
          ),
          if (onDelete != null)
            IconButton(
              tooltip: 'O\'chirish',
              onPressed: onDelete,
              icon: const Icon(Icons.delete_outline, color: AppColors.textSubtle),
            ),
        ],
      ),
    );
  }
}

class _Header extends StatelessWidget {
  final Profile profile;
  final bool isMe;
  final VoidCallback onEdit;
  const _Header({required this.profile, required this.isMe, required this.onEdit});

  @override
  Widget build(BuildContext context) {
    final p = profile;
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
                      ? OutlinedButton.icon(
                          style: OutlinedButton.styleFrom(minimumSize: const Size(0, 40)),
                          onPressed: onEdit,
                          icon: const Icon(Icons.edit, size: 18),
                          label: const Text('Tahrirlash'),
                        )
                      : const SizedBox(height: 40),
                ),
                const SizedBox(height: 12),
                Row(
                  children: [
                    Flexible(
                      child: Text(p.displayName,
                          style: const TextStyle(fontSize: 20, fontWeight: FontWeight.w800)),
                    ),
                    if (p.isVerified) ...[
                      const SizedBox(width: 6),
                      const VerifiedMark(),
                    ],
                  ],
                ),
                if (p.headline.isNotEmpty) ...[
                  const SizedBox(height: 6),
                  Text(p.headline, style: const TextStyle(fontSize: 14, color: Color(0xFF33444E))),
                ],
                if (p.location.isNotEmpty || p.originRegion.isNotEmpty) ...[
                  const SizedBox(height: 4),
                  Text(
                    [
                      if (p.location.isNotEmpty) p.location,
                      if (p.originRegion.isNotEmpty) 'asli ${p.originRegion}dan',
                    ].join(' · '),
                    style: const TextStyle(fontSize: 13, color: AppColors.textSubtle),
                  ),
                ],
                if (p.badges.isNotEmpty) ...[
                  const SizedBox(height: 10),
                  Wrap(
                    spacing: 6,
                    runSpacing: 6,
                    children: [for (final b in p.badges) Pill.badge(b)],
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
