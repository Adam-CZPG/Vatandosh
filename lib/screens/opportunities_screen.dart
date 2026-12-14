import 'package:flutter/material.dart';

import '../data/models.dart';
import '../data/repo.dart';
import '../theme.dart';
import '../widgets/common.dart';
import 'forms.dart';

/// Vatan uchun imkoniyatlar. Faqat admin (fond xodimi) qo'sha va o'chira oladi.
class OpportunitiesScreen extends StatefulWidget {
  const OpportunitiesScreen({super.key});

  @override
  State<OpportunitiesScreen> createState() => _OpportunitiesScreenState();
}

class _OpportunitiesScreenState extends State<OpportunitiesScreen> {
  late Future<List<Opportunity>> _future = Repo.opportunities();
  bool _isAdmin = false;

  @override
  void initState() {
    super.initState();
    Repo.myProfile().then((p) {
      if (mounted && p != null && p.isAdmin) setState(() => _isAdmin = true);
    }).catchError((_) {});
  }

  Future<void> _reload() async {
    setState(() => _future = Repo.opportunities());
    await _future;
  }

  Future<void> _add() async {
    final data = await Navigator.of(context).push<Map<String, dynamic>>(
      MaterialPageRoute(builder: (_) => const OpportunityForm()),
    );
    if (data == null) return;
    try {
      await Repo.addOpportunity(data);
      await _reload();
    } catch (e) {
      if (mounted) showSnack(context, friendlyError(e));
    }
  }

  Future<void> _delete(Opportunity o) async {
    if (!await confirm(context, '«${o.title}» o\'chirilsinmi?')) return;
    try {
      await Repo.deleteOpportunity(o.id);
      await _reload();
    } catch (e) {
      if (mounted) showSnack(context, friendlyError(e));
    }
  }

  void _details(Opportunity o) {
    showModalBottomSheet<void>(
      context: context,
      isScrollControlled: true,
      showDragHandle: true,
      builder: (_) => Padding(
        padding: const EdgeInsets.fromLTRB(24, 0, 24, 32),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(o.title, style: const TextStyle(fontSize: 20, fontWeight: FontWeight.w800)),
            const SizedBox(height: 6),
            Text([o.organization, o.location].where((s) => s.isNotEmpty).join(' · '),
                style: const TextStyle(color: AppColors.textMuted)),
            if (o.description.isNotEmpty) ...[
              const SizedBox(height: 14),
              Text(o.description, style: const TextStyle(height: 1.5)),
            ],
            if (o.contact.isNotEmpty) ...[
              const SizedBox(height: 14),
              const Text('Bog\'lanish:', style: TextStyle(fontWeight: FontWeight.w700)),
              SelectableText(o.contact),
            ],
          ],
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('Vatan uchun imkoniyatlar')),
      floatingActionButton: _isAdmin
          ? FloatingActionButton.extended(
              onPressed: _add, icon: const Icon(Icons.add), label: const Text('Qo\'shish'))
          : null,
      body: RefreshIndicator(
        onRefresh: _reload,
        child: FutureBuilder<List<Opportunity>>(
          future: _future,
          builder: (context, snap) {
            if (snap.connectionState != ConnectionState.done) {
              return const Center(child: CircularProgressIndicator());
            }
            if (snap.hasError) {
              return ErrorView(message: friendlyError(snap.error!), onRetry: _reload);
            }
            final list = snap.data!;
            if (list.isEmpty) {
              return const EmptyView(
                icon: Icons.work_outline,
                text: 'Hozircha e\'lon qilingan imkoniyatlar yo\'q. '
                    'Fond yangi ish o\'rinlari, mentorlik va loyihalarni shu yerda e\'lon qiladi.',
              );
            }
            return ListView.separated(
              padding: const EdgeInsets.fromLTRB(16, 16, 16, 90),
              itemCount: list.length,
              separatorBuilder: (_, __) => const SizedBox(height: 10),
              itemBuilder: (context, i) {
                final o = list[i];
                return Material(
                  color: AppColors.surface,
                  borderRadius: BorderRadius.circular(14),
                  child: InkWell(
                    borderRadius: BorderRadius.circular(14),
                    onTap: () => _details(o),
                    onLongPress: _isAdmin ? () => _delete(o) : null,
                    child: Padding(
                      padding: const EdgeInsets.all(16),
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Row(children: [
                            Pill(o.kindLabel),
                            const Spacer(),
                            if (o.deadline != null)
                              Text(
                                'Muddat: ${o.deadline!.day.toString().padLeft(2, '0')}.'
                                '${o.deadline!.month.toString().padLeft(2, '0')}.${o.deadline!.year}',
                                style: const TextStyle(fontSize: 12, color: AppColors.textSubtle),
                              ),
                          ]),
                          const SizedBox(height: 10),
                          Text(o.title, style: const TextStyle(fontSize: 16, fontWeight: FontWeight.w700)),
                          const SizedBox(height: 4),
                          Text([o.organization, o.location].where((s) => s.isNotEmpty).join(' · '),
                              style: const TextStyle(fontSize: 13, color: Color(0xFF33444E))),
                        ],
                      ),
                    ),
                  ),
                );
              },
            );
          },
        ),
      ),
    );
  }
}
