import 'package:dio/dio.dart';
import 'package:dio_cache_interceptor/dio_cache_interceptor.dart';
import 'package:flutter_dotenv/flutter_dotenv.dart';

class TmdbClient {
  late final Dio _dio;
  TmdbClient._(this._dio);

  static Future<TmdbClient> create() async {
    final cacheOptions = CacheOptions(
      store: MemCacheStore(),
      policy: CachePolicy.request,
      hitCacheOnErrorExcept: [401, 403],
      maxStale: const Duration(days: 7),
    );

    final dio = Dio(BaseOptions(
      baseUrl: 'https://api.themoviedb.org/3',
      connectTimeout: const Duration(seconds: 8),
      receiveTimeout: const Duration(seconds: 8),
      queryParameters: {
        'api_key': dotenv.env['TMDB_API_KEY'],
        'language': 'en-US',
      },
    ));

    dio.interceptors.add(DioCacheInterceptor(options: cacheOptions));
    return TmdbClient._(dio);
  }

  Future<Map<String, dynamic>> getJson(String path, {Map<String, dynamic>? query}) async {
    final resp = await _dio.get(path, queryParameters: query);
    return resp.data as Map<String, dynamic>;
  }

  Future<Map<String, dynamic>> trendingMovies({int page = 1}) =>
      getJson('/trending/movie/week', query: {'page': page});

  Future<Map<String, dynamic>> trendingTv({int page = 1}) =>
      getJson('/trending/tv/week', query: {'page': page});

  Future<Map<String, dynamic>> movieDetails(int id) =>
      getJson('/movie/$id', query: {'append_to_response': 'credits,similar,images'});

  Future<Map<String, dynamic>> tvDetails(int id) =>
      getJson('/tv/$id', query: {'append_to_response': 'aggregate_credits,similar,images'});

  Future<Map<String, dynamic>> searchMulti(String query, {int page = 1}) =>
      getJson('/search/multi', query: {
        'query': query,
        'page': page,
        'include_adult': false,
      });
}
