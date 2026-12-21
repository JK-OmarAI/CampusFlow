import 'package:dio/dio.dart';

import '../models/book_item.dart';
import 'demo_seed_service.dart';

enum LibrarySearchStatus { success, timeout, networkError, serverError }

class LibrarySearchResult {
  final List<BookItem> books;
  final LibrarySearchStatus status;
  final bool isFallbackSample;
  final bool hasMore;

  const LibrarySearchResult({
    required this.books,
    required this.status,
    this.isFallbackSample = false,
    this.hasMore = false,
  });
}

/// REST API client for the public Open Library Search API using Dio.
/// Returns structured timeout/network errors and supports a clearly labeled
/// sample fallback catalog when offline.
class LibraryApiService {
  final Dio _dio;

  LibraryApiService({Dio? dio})
    : _dio =
          dio ??
          Dio(
            BaseOptions(
              baseUrl: 'https://openlibrary.org',
              connectTimeout: const Duration(seconds: 8),
              receiveTimeout: const Duration(seconds: 10),
              headers: const {
                'Accept': 'application/json',
                'User-Agent': 'CampusFlowStudentApp/1.0',
              },
            ),
          );

  Future<LibrarySearchResult> searchBooks(String query, {int page = 1}) async {
    final trimmed = query.trim();
    if (trimmed.isEmpty) {
      return const LibrarySearchResult(
        books: [],
        status: LibrarySearchStatus.success,
      );
    }

    try {
      final response = await _dio.get<Map<String, dynamic>>(
        '/search.json',
        queryParameters: {
          'q': trimmed,
          'limit': 20,
          'page': page,
          'fields': 'key,title,author_name,cover_i,first_publish_year',
        },
      );

      final data = response.data;
      final docs = data!['docs'] as List<dynamic>;
      final total = data['numFound'] ?? data['num_found'];
      final books = docs
          .whereType<Map>()
          .map((e) => BookItem.fromOpenLibraryDoc(Map<String, dynamic>.from(e)))
          .toList();

      return LibrarySearchResult(
        books: books,
        hasMore:
            docs.isNotEmpty &&
            (total is int ? page * 20 < total : docs.length == 20),
        status: LibrarySearchStatus.success,
      );
    } on DioException catch (e) {
      final isTimeout =
          e.type == DioExceptionType.connectionTimeout ||
          e.type == DioExceptionType.receiveTimeout ||
          e.type == DioExceptionType.sendTimeout;

      return LibrarySearchResult(
        books: const [],
        status: isTimeout
            ? LibrarySearchStatus.timeout
            : e.response != null
            ? LibrarySearchStatus.serverError
            : LibrarySearchStatus.networkError,
      );
    } catch (_) {
      return const LibrarySearchResult(
        books: [],
        status: LibrarySearchStatus.serverError,
      );
    }
  }

  /// Clearly labeled local sample fallback filtered by query.
  LibrarySearchResult searchOfflineFallback(String query) {
    final q = query.trim().toLowerCase();
    final catalog = DemoSeedService.offlineFallbackCatalog();
    final filtered = q.isEmpty
        ? catalog
        : catalog
              .where(
                (b) =>
                    b.title.toLowerCase().contains(q) ||
                    b.author.toLowerCase().contains(q),
              )
              .toList();

    return LibrarySearchResult(
      books: filtered,
      status: LibrarySearchStatus.success,
      isFallbackSample: true,
    );
  }
}
