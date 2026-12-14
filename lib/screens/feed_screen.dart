import 'package:flutter/material.dart';

import '../data/models.dart';
import '../data/repo.dart';
import '../theme.dart';
import '../widgets/common.dart';
import 'profile_screen.dart';

/// Lenta: a'zolar va fondning yozuvlari.
class FeedScreen extends StatefulWidget {
  const FeedScreen({super.key});

  @override
  State<FeedScreen> createState() => _FeedScreenState();
}

class _FeedScreenState extends State<FeedScreen> {
  late Future<List<Post>> _future = Repo.posts();

  Future<void> _reload() async {
    setState(() => _future = Repo.posts());
    await _future;
  }

  Future<void> _compose() async {
    final text = await showDialog<String>(
      context: context,
      builder: (_) => const _ComposeDialog(),
    );
    if (text == null || text.trim().isEmpty) return;
    try {
      await Repo.addPost(text.trim());
      await _reload();
    } catch (e) {
      if (mounted) showSnack(context, friendlyError(e));
    }
  }

  Future<void> _delete(Post p) async {
    final ok = await confirm(context, 'Yozuvni o\'chirasizmi?');
    if (!ok) return;
    try {
      await Repo.deletePost(p.id);
      await _reload();
    } catch (e) {
      if (mounted) showSnack(context, friendlyError(e));
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Vatandosh',
            style: TextStyle(color: AppColors.primary, fontSize: 20, fontWeight: FontWeight.w800)),
      ),
      floatingActionButton: FloatingActionButton.extended(
        onPressed: _compose,
        icon: const Icon(Icons.edit),
        label: const Text('Yozish'),
      ),
      body: RefreshIndicator(
        onRefresh: _reload,
        child: FutureBuilder<List<Post>>(
          future: _future,
          builder: (context, snap) {
            if (snap.connectionState != ConnectionState.done) {
              return const Center(child: CircularProgressIndicator());
            }
            if (snap.hasError) {
              return ErrorView(message: friendlyError(snap.error!), onRetry: _reload);
            }
            final posts = snap.data!;
            if (posts.isEmpty) {
              return const EmptyView(
                icon: Icons.forum_outlined,
                text: 'Hali yozuvlar yo\'q. Birinchi bo\'lib yangiligingizni ulashing!',
              );
            }
            return ListView.separated(
              padding: const EdgeInsets.only(top: 10, bottom: 90),
              itemCount: posts.length,
              separatorBuilder: (_, __) => const SizedBox(height: 10),
              itemBuilder: (context, i) => _PostCard(
                post: posts[i],
                onDelete: posts[i].authorId == Repo.currentUserId ? () => _delete(posts[i]) : null,
              ),
            );
          },
        ),
      ),
    );
  }
}

class _PostCard extends StatelessWidget {
  final Post post;
  final VoidCallback? onDelete;
  const _PostCard({required this.post, this.onDelete});

  @override
  Widget build(BuildContext context) {
    final a = post.author;
    return Section(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          InkWell(
            onTap: () => Navigator.of(context).push(MaterialPageRoute(
                builder: (_) => ProfileScreen(profileId: post.authorId))),
            child: Row(
              children: [
                const AvatarPlaceholder(),
                const SizedBox(width: 10),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Row(children: [
                        Flexible(
                          child: Text(a?.displayName ?? 'A\'zo',
                              style: const TextStyle(fontWeight: FontWeight.w700)),
                        ),
                        if (a?.isVerified == true) ...[
                          const SizedBox(width: 4),
                          const VerifiedMark(size: 15),
                        ],
                      ]),
                      Text(
                        [if (a != null && a.headline.isNotEmpty) a.headline, timeAgo(post.createdAt)]
                            .join(' · '),
                        style: const TextStyle(fontSize: 12, color: AppColors.textSubtle),
                      ),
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
          ),
          const SizedBox(height: 10),
          Text(post.body, style: const TextStyle(fontSize: 14, height: 1.5)),
        ],
      ),
    );
  }
}

class _ComposeDialog extends StatefulWidget {
  const _ComposeDialog();

  @override
  State<_ComposeDialog> createState() => _ComposeDialogState();
}

class _ComposeDialogState extends State<_ComposeDialog> {
  final _c = TextEditingController();

  @override
  void dispose() {
    _c.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return AlertDialog(
      title: const Text('Yangi yozuv'),
      content: TextField(
        controller: _c,
        autofocus: true,
        maxLines: 6,
        minLines: 3,
        maxLength: 3000,
        decoration: const InputDecoration(
          hintText: 'Yangiligingiz, savolingiz yoki taklifingiz…',
          border: OutlineInputBorder(),
        ),
      ),
      actions: [
        TextButton(onPressed: () => Navigator.pop(context), child: const Text('Bekor qilish')),
        FilledButton(
          style: FilledButton.styleFrom(minimumSize: const Size(0, 44)),
          onPressed: () => Navigator.pop(context, _c.text),
          child: const Text('Joylash'),
        ),
      ],
    );
  }
}
