import 'package:flutter/material.dart';
import 'package:posts_offline/features/posts/domain/entities/post.dart';

class PostListItem extends StatelessWidget {
  const PostListItem({required this.post, super.key});

  final Post post;

  @override
  Widget build(BuildContext context) {
    final textTheme = Theme.of(context).textTheme;

    return Card(
      elevation: 0,
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(8)),
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              post.title,
              style: textTheme.titleMedium,
            ),
            const SizedBox(height: 8),
            Text(
              post.body,
              style: textTheme.bodyMedium,
            ),
          ],
        ),
      ),
    );
  }
}
