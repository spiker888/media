import 'package:cached_network_image/cached_network_image.dart';
import 'package:flutter/material.dart';
import 'package:flutter_dotenv/flutter_dotenv.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../providers/tmdb_providers.dart';
import '../widgets/poster_card.dart';
import '../../services/watchlist_service.dart';

class TvDetailsPage extends ConsumerWidget {
  final int tvId;
  const TvDetailsPage({super.key, required this.tvId});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final async = ref.watch(tvDetailsProvider(tvId)); // провайдер для TV
    final imgBase = dotenv.env['TMDB_IMG_BASE'] ?? 'https://image.tmdb.org/t/p';

    return async.when(
      loading: () => const Scaffold(
        body: Center(child: CircularProgressIndicator()),
      ),
      error: (e, _) => Scaffold(
        appBar: AppBar(title: const Text('Details')),
        body: Center(child: Text('Error: $e')),
      ),
      data: (data) {
        final title = (data['name'] as String?) ??
            (data['original_name'] as String?) ??
            '—';

        final overview = (data['overview'] as String?) ?? '';
        final backdrop = data['backdrop_path'] as String?;
        final posterPath = data['poster_path'] as String?;

        final genres = (data['genres'] as List? ?? [])
            .cast<Map<String, dynamic>>()
            .map((g) => g['name'] as String? ?? '')
            .where((e) => e.isNotEmpty)
            .toList();

        final cast = ((data['credits']?['cast']) as List? ?? [])
            .cast<Map<String, dynamic>>()
            .take(20)
            .toList();

        final similar = ((data['similar']?['results']) as List? ?? [])
            .cast<Map<String, dynamic>>()
            .take(12)
            .toList();

        return Scaffold(
          appBar: AppBar(
            title: Text(title.isEmpty ? 'Details' : title),
            actions: [
              IconButton(
                tooltip: 'Add to watchlist',
                icon: const Icon(Icons.bookmark_add_outlined),
                onPressed: () async {
                  try {
                    final posterUrl =
                    posterPath != null ? '$imgBase/w500$posterPath' : '';
                    await addToWatchlist(
                      title: title,
                      posterUrl: posterUrl,
                      type: 'tv',
                      tmdbId: tvId,
                    );
                    if (context.mounted) {
                      ScaffoldMessenger.of(context).showSnackBar(
                        const SnackBar(content: Text('Added to watchlist')),
                      );
                    }
                  } catch (e) {
                    if (context.mounted) {
                      ScaffoldMessenger.of(context).showSnackBar(
                        SnackBar(content: Text('Sign in to use watchlist ($e)')),
                      );
                    }
                  }
                },
              ),
            ],
          ),
          body: SingleChildScrollView(
            padding: const EdgeInsets.only(bottom: 24),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                if (backdrop != null)
                  AspectRatio(
                    aspectRatio: 16 / 9,
                    child: CachedNetworkImage(
                      imageUrl: '$imgBase/w780$backdrop',
                      fit: BoxFit.cover,
                    ),
                  ),
                Padding(
                  padding: const EdgeInsets.all(16),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        title,
                        style: Theme.of(context).textTheme.headlineSmall,
                      ),
                      const SizedBox(height: 8),

                      if (genres.isNotEmpty)
                        Wrap(
                          spacing: 8,
                          runSpacing: 4,
                          children: [
                            for (final g in genres) Chip(label: Text(g)),
                          ],
                        ),

                      const SizedBox(height: 12),

                      if (overview.isNotEmpty) Text(overview),

                      const SizedBox(height: 16),

                      if (cast.isNotEmpty) ...[
                        Text('Cast', style: Theme.of(context).textTheme.titleMedium),
                        const SizedBox(height: 8),
                        SizedBox(
                          height: 180,
                          child: ListView.separated(
                            scrollDirection: Axis.horizontal,
                            itemCount: cast.length,
                            separatorBuilder: (_, __) => const SizedBox(width: 8),
                            padding: const EdgeInsets.symmetric(horizontal: 4),
                            itemBuilder: (_, i) {
                              final c = cast[i];
                              final name = c['name'] as String? ?? '';
                              final profile = c['profile_path'] as String?;
                              return SizedBox(
                                width: 100,
                                child: Column(
                                  children: [
                                    ClipRRect(
                                      borderRadius: BorderRadius.circular(12),
                                      child: AspectRatio(
                                        aspectRatio: 2 / 3,
                                        child: profile == null
                                            ? Container(color: Colors.grey.shade300)
                                            : CachedNetworkImage(
                                          imageUrl: '$imgBase/w185$profile',
                                          fit: BoxFit.cover,
                                        ),
                                      ),
                                    ),
                                    const SizedBox(height: 6),
                                    Text(
                                      name,
                                      maxLines: 2,
                                      overflow: TextOverflow.ellipsis,
                                      textAlign: TextAlign.center,
                                      style: Theme.of(context).textTheme.bodySmall,
                                    ),
                                  ],
                                ),
                              );
                            },
                          ),
                        ),
                        const SizedBox(height: 16),
                      ],

                      if (similar.isNotEmpty) ...[
                        Text('Similar', style: Theme.of(context).textTheme.titleMedium),
                        const SizedBox(height: 8),
                        GridView.builder(
                          shrinkWrap: true,
                          physics: const NeverScrollableScrollPhysics(),
                          padding: const EdgeInsets.symmetric(vertical: 8),
                          gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
                            crossAxisCount: 3,
                            childAspectRatio: 0.66,
                            crossAxisSpacing: 8,
                            mainAxisSpacing: 8,
                          ),
                          itemCount: similar.length,
                          itemBuilder: (_, i) {
                            final it = similar[i];
                            return PosterCard(
                              id: it['id'] as int,
                              title: (it['name'] as String?) ??
                                  (it['original_name'] as String?) ??
                                  '—',
                              posterPath: it['poster_path'] as String?,
                              onTap: () {
                                Navigator.of(context).push(
                                  MaterialPageRoute(
                                    builder: (_) => TvDetailsPage(
                                      tvId: it['id'] as int,
                                    ),
                                  ),
                                );
                              },
                            );
                          },
                        ),
                      ],
                    ],
                  ),
                ),
              ],
            ),
          ),
        );
      },
    );
  }
}
