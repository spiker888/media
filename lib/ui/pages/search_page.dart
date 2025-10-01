import 'dart:async';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:infinite_scroll_pagination/infinite_scroll_pagination.dart';
import '../../providers/tmdb_providers.dart';
import '../widgets/poster_card.dart';
import 'movie_details_page.dart';

class SearchPage extends ConsumerStatefulWidget {
  const SearchPage({super.key});

  @override
  ConsumerState<SearchPage> createState() => _SearchPageState();
}

class _SearchPageState extends ConsumerState<SearchPage> {
  final _controller = TextEditingController();
  final _paging = PagingController<int, Map<String, dynamic>>(firstPageKey: 1);
  Timer? _debounce;
  String _query = '';

  @override
  void initState() {
    super.initState();
    _paging.addPageRequestListener(_fetch);
  }

  @override
  void dispose() {
    _debounce?.cancel();
    _controller.dispose();
    _paging.dispose();
    super.dispose();
  }

  void _onChanged(String value) {
    _debounce?.cancel();
    _debounce = Timer(const Duration(milliseconds: 450), () {
      _query = value.trim();
      _paging.refresh();
    });
  }

    Future<void> _fetch(int page) async {
      if (_query.isEmpty) {
        _paging.value = const PagingState(nextPageKey: null, error: null, itemList: []);
        return;
      }
      try {
        final client = await ref.read(tmdbClientProvider.future);
        if (!mounted) return;

        final data = await client.searchMulti(_query, page: page);
        if (!mounted) return;

        final raw = (data['results'] as List).cast<Map<String, dynamic>>();
        final results = raw.where((e) {
          final t = e['media_type'];
          return t == 'movie' || t == 'tv';
        }).toList();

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
  Widget build(BuildContext context) {
    final bottom = MediaQuery.of(context).padding.bottom + kBottomNavigationBarHeight + 12;

    return SafeArea(
      child: Column(
        children: [
          Padding(
            padding: const EdgeInsets.fromLTRB(12, 12, 12, 0),
            child: TextField(
              controller: _controller,
              onChanged: _onChanged,
              decoration: InputDecoration(
                hintText: 'Search movies & TV...',
                prefixIcon: const Icon(Icons.search),
                border: OutlineInputBorder(borderRadius: BorderRadius.circular(12)),
              ),
            ),
          ),
          const SizedBox(height: 8),
          Expanded(
            child: PagedGridView<int, Map<String, dynamic>>(
              padding: EdgeInsets.fromLTRB(12, 0, 12, bottom),
              pagingController: _paging,
              gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
                crossAxisCount: 3, childAspectRatio: 0.66, mainAxisSpacing: 12, crossAxisSpacing: 12,
              ),
              builderDelegate: PagedChildBuilderDelegate<Map<String, dynamic>>(
                itemBuilder: (_, item, __) {
                  final type = item['media_type'] as String? ?? 'movie';
                  final title = (type == 'tv') ? (item['name'] as String?) : (item['title'] as String?);
                  return PosterCard(
                    id: item['id'] as int,
                    title: title ?? '—',
                    posterPath: item['poster_path'] as String?,
                    onTap: () {
                      if (type == 'movie') {
                        Navigator.of(context).push(
                          MaterialPageRoute(
                            builder: (_) => MovieDetailsPage(movieId: item['id'] as int),
                          ),
                        );
                      } else {
                        ScaffoldMessenger.of(context).showSnackBar(
                          const SnackBar(content: Text('TV details coming soon')),
                        );
                      }
                    },
                  );
                },
                firstPageProgressIndicatorBuilder: (_) => const Center(child: CircularProgressIndicator()),
                newPageProgressIndicatorBuilder: (_) => const Center(child: CircularProgressIndicator()),
                noItemsFoundIndicatorBuilder: (_) => const Center(child: Text('Ничего не найдено')),
              ),
            ),
          ),
        ],
      ),
    );
  }
}
