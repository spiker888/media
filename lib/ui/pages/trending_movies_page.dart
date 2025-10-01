import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:infinite_scroll_pagination/infinite_scroll_pagination.dart';
import '../../providers/tmdb_providers.dart';
import '../widgets/poster_card.dart';
import 'movie_details_page.dart';

class TrendingMoviesPage extends ConsumerStatefulWidget {
  const TrendingMoviesPage({super.key});

  @override
  ConsumerState<TrendingMoviesPage> createState() => _TrendingMoviesPageState();
}

class _TrendingMoviesPageState extends ConsumerState<TrendingMoviesPage> {
  final _paging = PagingController<int, Map<String, dynamic>>(firstPageKey: 1);

  @override
  void initState() {
    super.initState();
    _paging.addPageRequestListener(_fetch);
  }

    Future<void> _fetch(int page) async {
      try {
        final client = await ref.read(tmdbClientProvider.future);
        if (!mounted) return;

        final data = await client.trendingMovies(page: page);
        if (!mounted) return;

        final results = (data['results'] as List).cast<Map<String, dynamic>>();
        final totalPages = data['total_pages'] as int? ?? 1;
        final isLast = page >= totalPages;
        if (!mounted) return;

        if (isLast) {
          _paging.appendLastPage(results);
        } else {
          _paging.appendPage(results, page + 1);
        }
      } catch (e) {
        if (!mounted) return;
        _paging.error = e;
      }
    }


  @override
  void dispose() {
    _paging.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final bottom = MediaQuery.of(context).padding.bottom + kBottomNavigationBarHeight + 12;

    return SafeArea(
      child: PagedGridView<int, Map<String, dynamic>>(
        padding: EdgeInsets.fromLTRB(12, 12, 12, bottom),
        pagingController: _paging,
        gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
          crossAxisCount: 3,
          childAspectRatio: 0.66,
          mainAxisSpacing: 12,
          crossAxisSpacing: 12,
        ),
        builderDelegate: PagedChildBuilderDelegate<Map<String, dynamic>>(
          itemBuilder: (_, item, __) => PosterCard(
            id: item['id'] as int,
            title: (item['title'] as String?) ?? '—',
            posterPath: item['poster_path'] as String?,
            onTap: () {
              Navigator.of(context).push(
                MaterialPageRoute(
                  builder: (_) => MovieDetailsPage(movieId: item['id'] as int),
                ),
              );
            },
          ),
          firstPageProgressIndicatorBuilder: (_) => const Center(child: CircularProgressIndicator()),
          newPageProgressIndicatorBuilder: (_) => const Center(child: CircularProgressIndicator()),
          noItemsFoundIndicatorBuilder: (_) => const Center(child: Text('Пусто')),
        ),
      ),
    );
  }
}
