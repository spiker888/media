import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../net/tmdb_client.dart';

final tmdbClientProvider = FutureProvider<TmdbClient>((ref) async {
  return TmdbClient.create();
});

final movieDetailsProvider =
    FutureProvider.family<Map<String, dynamic>, int>((ref, id) async {
  final c = await ref.watch(tmdbClientProvider.future);
  return c.movieDetails(id);
});

// NEW: детали сериала
final tvDetailsProvider =
    FutureProvider.family<Map<String, dynamic>, int>((ref, id) async {
  final c = await ref.watch(tmdbClientProvider.future);
  return c.tvDetails(id);
});
