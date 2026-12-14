import 'package:flutter/material.dart';

import '../data/mock_data.dart';
import '../theme.dart';
import '../widgets/common.dart';

/// 3-ekran: lenta (fond e'lonlari va a'zolar yangiliklari).
class FeedScreen extends StatelessWidget {
  const FeedScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Vatandosh', style: TextStyle(color: AppColors.primary, fontSize: 20, fontWeight: FontWeight.w800)),
        actions: [
          IconButton(
            tooltip: 'Bildirishnomalar',
            onPressed: () {},
            icon: const Icon(Icons.notifications_none),
          ),
        ],
      ),
      body: ListView.separated(
        padding: const EdgeInsets.only(top: 10, bottom: 20),
        itemCount: posts.length + 1,
        separatorBuilder: (_, __) => const SizedBox(height: 10),
        itemBuilder: (context, i) {
          if (i == posts.length) return const _Suggestion();
          return _PostCard(post: posts[i]);
        },
      ),
    );
  }
}

class _PostCard extends StatelessWidget {
  final Post post;
  const _PostCard({required this.post});

  @override
  Widget build(BuildContext context) {
    return Section(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              AvatarPlaceholder(
                square: post.official,
                color: post.official ? AppColors.primary : const Color(0xFFD7E6EB),
              ),
              const SizedBox(width: 10),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(post.author, style: const TextStyle(fontWeight: FontWeight.w700)),
                    Text(post.meta, style: const TextStyle(fontSize: 12, color: AppColors.textSubtle)),
                  ],
                ),
              ),
            ],
          ),
          const SizedBox(height: 10),
          Text(post.body, style: const TextStyle(fontSize: 14, height: 1.5)),
          if (post.tag != null) ...[
            const SizedBox(height: 10),
            Pill(post.tag!, background: AppColors.greenSoft, foreground: AppColors.greenText),
          ],
          const Divider(height: 24),
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceAround,
            children: [
              TextButton(onPressed: () {}, child: const Text('Tabriklash')),
              TextButton(onPressed: () {}, child: const Text('Izoh')),
              TextButton(onPressed: () {}, child: const Text('Ulashish')),
            ],
          ),
        ],
      ),
    );
  }
}

class _Suggestion extends StatelessWidget {
  const _Suggestion();

  @override
  Widget build(BuildContext context) {
    final m = members[1];
    return Section(
      title: 'Siz uchun tavsiya',
      child: Row(
        children: [
          const AvatarPlaceholder(color: Color(0xFFF0EBE3)),
          const SizedBox(width: 10),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(m.name, style: const TextStyle(fontWeight: FontWeight.w700)),
                Text('${m.headline} · ${m.location}',
                    style: const TextStyle(fontSize: 12, color: AppColors.textSubtle)),
              ],
            ),
          ),
          OutlinedButton(
            style: OutlinedButton.styleFrom(
              minimumSize: const Size(0, 40),
              foregroundColor: AppColors.primary,
              side: const BorderSide(color: AppColors.primary, width: 1.5),
            ),
            onPressed: () {},
            child: const Text('Bog\'lanish'),
          ),
        ],
      ),
    );
  }
}
