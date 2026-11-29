
import 'package:dio/dio.dart';

import 'package:myanime_1/anime.dart';
import 'package:myanime_1/api_exception.dart';
import 'package:myanime_1/api_client.dart';

class AnimePage {
  final List<Anime> animes;
  final bool hasNext;

  const AnimePage({
    required this.animes,
    required this.hasNext,
  });
}

class AnimeService {
  static const String _fields =
      'canonicalTitle,description,averageRating,posterImage,coverImage';

  static List<Anime> _parseAnimeList(dynamic data) {
    if (data is! List) return [];

    return data
        .whereType<Map>()
        .map(
          (item) => Anime.fromJson(
            Map<String, dynamic>.from(item),
          ),
        )
        .toList();
  }

  // Load upcoming anime with pagination.
  static Future<AnimePage> getPageData({
    int offset = 0,
  }) async {
    try {
      final response = await ApiClient.dio.get(
        '/anime',
        queryParameters: {
          'filter[status]': 'upcoming',
          'fields[anime]': _fields,
          'page[limit]': 20,
          'page[offset]': offset,
        },
      );

      final responseData = response.data;
      final data = responseData['data'];
      final links = responseData['links'];

      return AnimePage(
        animes: _parseAnimeList(data),
        hasNext: links is Map && links['next'] != null,
      );
    } on DioException catch (e) {
      throw ApiException.fromDioException(e);
    } catch (e) {
      throw const ApiException(
        'Failed to read data from the server.',
      );
    }
  }

  // Search all matching anime.
  static Future<List<Anime>> searchAllAnime(
    String query,
  ) async {
    try {
      final List<Anime> results = [];
      int offset = 0;
      bool hasNext = true;

      while (hasNext) {
        final response = await ApiClient.dio.get(
          '/anime',
          queryParameters: {
            'filter[text]': query,
            'fields[anime]': _fields,
            'page[limit]': 20,
            'page[offset]': offset,
          },
        );

        final responseData = response.data;
        final data = responseData['data'];
        final links = responseData['links'];

        final pageAnimes = _parseAnimeList(data);

        results.addAll(pageAnimes);
        offset += pageAnimes.length;

        hasNext = links is Map &&
            links['next'] != null &&
            pageAnimes.isNotEmpty;
      }

      return results;
    } on DioException catch (e) {
      throw ApiException.fromDioException(e);
    } catch (e) {
      throw const ApiException(
        'Failed to search anime.',
      );
    }
  }

  // Load all favorite anime IDs in one request.
  static Future<List<Anime>> getFavorites(
    List<String> ids,
  ) async {
    if (ids.isEmpty) return [];

    try {
      final response = await ApiClient.dio.get(
        '/anime',
        queryParameters: {
          'filter[id]': ids.join(','),
          'fields[anime]': _fields,
          'page[limit]': 20,
        },
      );

      return _parseAnimeList(response.data['data']);
    } on DioException catch (e) {
      throw ApiException.fromDioException(e);
    } catch (e) {
      throw const ApiException(
        'Failed to load favourite anime.',
      );
    }
  }
}
