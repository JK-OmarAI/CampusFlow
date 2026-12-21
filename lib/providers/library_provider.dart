import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../models/book_item.dart';
import '../services/demo_seed_service.dart';
import '../services/library_api_service.dart';
import '../services/storage_service.dart';
import 'auth_provider.dart';
import 'storage_provider.dart';

final libraryApiServiceProvider = Provider<LibraryApiService>((ref) {
  return LibraryApiService();
});

class LibraryState {
  final String query;
  final List<BookItem> results;
  final List<BookItem> favorites;
  final bool isLoading;
  final bool hasSearched;
  final LibrarySearchStatus? error;
  final int page;
  final bool hasMore;
  final bool isFallbackSample;

  const LibraryState({
    this.query = '',
    this.results = const [],
    this.favorites = const [],
    this.isLoading = false,
    this.hasSearched = false,
    this.error,
    this.page = 0,
    this.hasMore = false,
    this.isFallbackSample = false,
  });

  bool isFavorite(String bookId) => favorites.any((b) => b.id == bookId);

  LibraryState copyWith({
    String? query,
    List<BookItem>? results,
    List<BookItem>? favorites,
    bool? isLoading,
    bool? hasSearched,
    LibrarySearchStatus? error,
    int? page,
    bool? hasMore,
    bool clearError = false,

    bool? isFallbackSample,
  }) {
    return LibraryState(
      query: query ?? this.query,
      results: results ?? this.results,
      favorites: favorites ?? this.favorites,
      isLoading: isLoading ?? this.isLoading,
      hasSearched: hasSearched ?? this.hasSearched,
      error: clearError ? null : (error ?? this.error),
      page: page ?? this.page,
      hasMore: hasMore ?? this.hasMore,
      isFallbackSample: isFallbackSample ?? this.isFallbackSample,
    );
  }
}

class LibraryNotifier extends Notifier<LibraryState> {
  /// Monotonic counter used to discard stale out-of-order search responses.
  int _searchRequestId = 0;

  String? get _userId => ref.read(authProvider).currentUser?.id;

  @override
  LibraryState build() {
    _searchRequestId++;
    final storage = ref.watch(storageServiceProvider);
    final userId = ref.watch(authProvider.select((s) => s.currentUser?.id));
    if (userId == null) return const LibraryState();

    final key = StorageService.scopedKey(
      StorageService.keyFavoriteBooks,
      userId,
    );
    final favorites = storage.readJsonList(key).map(BookItem.fromJson).toList();
    return LibraryState(favorites: favorites);
  }

  Future<void> search(String query) async {
    _searchRequestId++;
    final trimmed = query.trim();
    state = LibraryState(
      query: trimmed,
      favorites: state.favorites,
      hasSearched: trimmed.isNotEmpty,
    );
    if (trimmed.isNotEmpty) await _fetchPage();
  }

  Future<void> loadMore() async {
    if (state.hasMore && !state.isLoading && state.error == null) {
      await _fetchPage();
    }
  }

  Future<void> retry() async {
    if (state.error != null && !state.isLoading) await _fetchPage();
  }

  Future<void> _fetchPage() async {
    final requestId = ++_searchRequestId;
    final page = state.page + 1;
    state = state.copyWith(isLoading: true, clearError: true);
    final result = await ref
        .read(libraryApiServiceProvider)
        .searchBooks(state.query, page: page);
    if (requestId != _searchRequestId) return;
    if (result.status != LibrarySearchStatus.success) {
      state = state.copyWith(isLoading: false, error: result.status);
      return;
    }
    final ids = state.results.map((b) => b.id).toSet();
    final added = result.books.where((b) => ids.add(b.id)).toList();
    state = state.copyWith(
      results: [...state.results, ...added],
      page: page,
      hasMore: result.hasMore && added.isNotEmpty,
      isLoading: false,
    );
  }

  void browseOfflineFallback() {
    _searchRequestId++;
    final api = ref.read(libraryApiServiceProvider);
    final fallback = api.searchOfflineFallback(state.query);
    state = state.copyWith(
      results: fallback.books,
      isLoading: false,
      hasSearched: true,
      clearError: true,
      page: 0,
      hasMore: false,
      isFallbackSample: true,
    );
  }

  Future<bool> toggleFavorite(BookItem book) async {
    final exists = state.isFavorite(book.id);
    final next = exists
        ? state.favorites.where((b) => b.id != book.id).toList()
        : [book, ...state.favorites];
    final previous = state.favorites;
    state = state.copyWith(favorites: next);
    final ok = await _persistFavorites(next);
    if (!ok) state = state.copyWith(favorites: previous);
    return ok;
  }

  Future<void> loadSampleFavorites() async {
    final existingIds = state.favorites.map((b) => b.id).toSet();
    final samples = DemoSeedService.sampleFavoriteBooks()
        .where((b) => !existingIds.contains(b.id))
        .toList();
    if (samples.isEmpty) return;
    final next = [...state.favorites, ...samples];
    state = state.copyWith(favorites: next);
    await _persistFavorites(next);
  }

  Future<void> removeSampleFavorites() async {
    final next = state.favorites.where((b) => !b.isSample).toList();
    state = state.copyWith(favorites: next);
    await _persistFavorites(next);
  }

  Future<void> clearFavorites() async {
    state = state.copyWith(favorites: []);
    await _persistFavorites([]);
  }

  Future<bool> _persistFavorites(List<BookItem> items) async {
    final userId = _userId;
    if (userId == null) return false;
    try {
      final storage = ref.read(storageServiceProvider);
      final key = StorageService.scopedKey(
        StorageService.keyFavoriteBooks,
        userId,
      );
      await storage.writeJsonList(key, items.map((b) => b.toJson()).toList());
      return true;
    } on StorageException catch (e) {
      ref.read(storageErrorProvider.notifier).state = e.message;
      return false;
    }
  }
}

final libraryProvider = NotifierProvider<LibraryNotifier, LibraryState>(
  LibraryNotifier.new,
);
