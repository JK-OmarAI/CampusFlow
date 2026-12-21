import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';

import '../../core/l10n/app_localizations.dart';
import '../../core/theme/app_theme.dart';
import '../../core/widgets/empty_state.dart';
import '../../core/widgets/sample_badge.dart';
import '../../models/book_item.dart';
import '../../providers/library_provider.dart';
import '../../services/library_api_service.dart';

class LibraryScreen extends ConsumerStatefulWidget {
  const LibraryScreen({super.key});

  @override
  ConsumerState<LibraryScreen> createState() => _LibraryScreenState();
}

class _LibraryScreenState extends ConsumerState<LibraryScreen> {
  final _searchCtrl = TextEditingController();

  @override
  void dispose() {
    _searchCtrl.dispose();
    super.dispose();
  }

  void _runSearch() {
    FocusScope.of(context).unfocus();
    ref.read(libraryProvider.notifier).search(_searchCtrl.text);
  }

  @override
  Widget build(BuildContext context) {
    final state = ref.watch(libraryProvider);
    final notifier = ref.read(libraryProvider.notifier);
    final l10n = context.l10n;

    return DefaultTabController(
      length: 2,
      child: Scaffold(
        appBar: AppBar(
          title: Text(l10n.studyLibrary),
          bottom: TabBar(
            tabs: [
              Tab(text: l10n.searchBooks),
              Tab(text: l10n.favoritesTab(state.favorites.length)),
            ],
          ),
        ),
        body: SafeArea(
          child: TabBarView(
            children: [
              // Search Tab
              Column(
                children: [
                  Padding(
                    padding: const EdgeInsets.fromLTRB(16, 12, 16, 8),
                    child: Row(
                      children: [
                        Expanded(
                          child: TextField(
                            key: const Key('library_search_field'),
                            controller: _searchCtrl,
                            textInputAction: TextInputAction.search,
                            onSubmitted: (_) => _runSearch(),
                            decoration: InputDecoration(
                              hintText: l10n.searchLibraryHint,
                              prefixIcon: const Icon(Icons.search_rounded),
                              suffixIcon: _searchCtrl.text.isNotEmpty
                                  ? IconButton(
                                      icon: const Icon(Icons.clear_rounded),
                                      onPressed: () {
                                        _searchCtrl.clear();
                                        notifier.search('');
                                        setState(() {});
                                      },
                                    )
                                  : null,
                            ),
                            onChanged: (_) => setState(() {}),
                          ),
                        ),
                        const SizedBox(width: 8),
                        FilledButton(
                          onPressed: state.isLoading ? null : _runSearch,
                          child: Text(l10n.go),
                        ),
                      ],
                    ),
                  ),
                  if (state.isFallbackSample)
                    Container(
                      width: double.infinity,
                      margin: const EdgeInsets.fromLTRB(16, 4, 16, 8),
                      padding: const EdgeInsets.all(10),
                      decoration: BoxDecoration(
                        color: AppColors.violet.withValues(alpha: 0.14),
                        borderRadius: BorderRadius.circular(12),
                        border: Border.all(
                          color: AppColors.violet.withValues(alpha: 0.4),
                        ),
                      ),
                      child: Row(
                        children: [
                          const Icon(
                            Icons.offline_pin_rounded,
                            size: 18,
                            color: AppColors.violet,
                          ),
                          const SizedBox(width: 8),
                          Expanded(
                            child: Text(
                              l10n.offlineSampleBanner,
                              style: const TextStyle(fontSize: 12),
                            ),
                          ),
                        ],
                      ),
                    ),
                  Expanded(child: _buildSearchBody(context, state, notifier)),
                ],
              ),

              // Favorites Tab
              state.favorites.isEmpty
                  ? EmptyState(
                      icon: Icons.bookmark_border_rounded,
                      title: l10n.noFavoritesTitle,
                      message: l10n.noFavoritesMsg,
                    )
                  : ListView.separated(
                      padding: const EdgeInsets.all(16),
                      itemCount: state.favorites.length,
                      separatorBuilder: (_, _) => const SizedBox(height: 10),
                      itemBuilder: (context, index) {
                        final book = state.favorites[index];
                        return _BookCard(
                          key: ValueKey(book.id),
                          book: book,
                          isFavorite: true,
                          onToggleFavorite: () => notifier.toggleFavorite(book),
                        );
                      },
                    ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildSearchBody(
    BuildContext context,
    LibraryState state,
    LibraryNotifier notifier,
  ) {
    final l10n = context.l10n;
    if (state.results.isEmpty && state.isLoading) {
      return Center(
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            const CircularProgressIndicator(),
            const SizedBox(height: 12),
            Text(l10n.searchingOpenLibrary),
          ],
        ),
      );
    }

    if (state.results.isEmpty && state.error != null) {
      return Center(
        child: SingleChildScrollView(
          child: _errorPanel(context, state.error!, notifier),
        ),
      );
    }
    if (!state.hasSearched) {
      return Center(
        child: SingleChildScrollView(child: _intro(context, notifier)),
      );
    }
    if (state.results.isEmpty) {
      return Center(
        child: SingleChildScrollView(
          child: EmptyState(
            icon: Icons.search_off_rounded,
            title: l10n.noBooksFound,
            message: l10n.noBooksForQuery(state.query),
            actionLabel: l10n.browseSampleFallback,
            onAction: notifier.browseOfflineFallback,
          ),
        ),
      );
    }
    return NotificationListener<ScrollUpdateNotification>(
      onNotification: (event) {
        if (event.depth == 0 &&
            event.metrics.extentAfter < 300 &&
            (event.scrollDelta ?? 0) > 0) {
          notifier.loadMore();
        }
        return false;
      },
      child: ListView.separated(
        key: ValueKey((state.query, state.isFallbackSample)),
        padding: const EdgeInsets.fromLTRB(16, 6, 16, 24),
        itemCount: state.results.length + (state.hasMore ? 1 : 0),
        separatorBuilder: (_, _) => const SizedBox(height: 10),
        itemBuilder: (context, index) {
          if (index == state.results.length) {
            if (state.error != null) {
              return _errorPanel(context, state.error!, notifier);
            }
            if (state.isLoading) {
              return const Center(child: CircularProgressIndicator());
            }
            return TextButton(
              onPressed: notifier.loadMore,
              child: Text(l10n.moreBooks),
            );
          }
          final book = state.results[index];
          return _BookCard(
            book: book,
            isFavorite: state.isFavorite(book.id),
            onToggleFavorite: () => notifier.toggleFavorite(book),
          );
        },
      ),
    );
  }

  Widget _errorPanel(
    BuildContext context,
    LibrarySearchStatus error,
    LibraryNotifier notifier,
  ) {
    final l10n = context.l10n;
    final server = error == LibrarySearchStatus.serverError;
    return Center(
      child: Padding(
        padding: const EdgeInsets.all(24),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Icon(
              error == LibrarySearchStatus.timeout
                  ? Icons.hourglass_disabled_rounded
                  : server
                  ? Icons.cloud_off_rounded
                  : Icons.wifi_off_rounded,
              size: 42,
              color: AppColors.amber,
            ),
            const SizedBox(height: 12),
            Text(
              error == LibrarySearchStatus.timeout
                  ? l10n.requestTimedOut
                  : server
                  ? l10n.libraryServerError
                  : l10n.connectionUnavailable,
              style: Theme.of(context).textTheme.titleMedium
                  ?.copyWith(fontWeight: FontWeight.w700),
            ),
            const SizedBox(height: 6),
            Text(
              error == LibrarySearchStatus.timeout
                  ? l10n.timeoutErrorMsg
                  : server
                  ? l10n.libraryServerMessage
                  : l10n.networkErrorMsg,
              textAlign: TextAlign.center,
              style: Theme.of(context).textTheme.bodyMedium?.copyWith(
                color: Theme.of(context).colorScheme.onSurfaceVariant,
              ),
            ),
            const SizedBox(height: 16),
            Wrap(
              spacing: 10,
              runSpacing: 10,
              alignment: WrapAlignment.center,
              children: [
                FilledButton.icon(
                  onPressed: notifier.retry,
                  icon: const Icon(Icons.refresh_rounded, size: 18),
                  label: Text(l10n.retry),
                ),
                OutlinedButton.icon(
                  onPressed: notifier.browseOfflineFallback,
                  icon: const Icon(Icons.auto_stories_outlined, size: 18),
                  label: Text(l10n.browseSampleFallback),
                ),
              ],
            ),
          ],
        ),
      ),
    );
  }

  Widget _intro(BuildContext context, LibraryNotifier notifier) {
    final l10n = context.l10n;
    return Padding(
      padding: const EdgeInsets.all(24),
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          const Icon(
            Icons.local_library_rounded,
            size: 48,
            color: AppColors.indigo,
          ),
          const SizedBox(height: 12),
          Text(
            l10n.exploreStudyRefs,
            style: Theme.of(context).textTheme.titleMedium
                ?.copyWith(fontWeight: FontWeight.w700),
          ),
          const SizedBox(height: 6),
          Text(
            l10n.libraryIntro,
            textAlign: TextAlign.center,
            style: Theme.of(context).textTheme.bodyMedium?.copyWith(
              color: Theme.of(context).colorScheme.onSurfaceVariant,
            ),
          ),
          const SizedBox(height: 16),
          Wrap(
            spacing: 8,
            runSpacing: 8,
            alignment: WrapAlignment.center,
            children: [
              ActionChip(
                label: const Text('Algorithms'),
                onPressed: () {
                  _searchCtrl.text = 'Algorithms';
                  _runSearch();
                },
              ),
              ActionChip(
                label: const Text('Clean Code'),
                onPressed: () {
                  _searchCtrl.text = 'Clean Code';
                  _runSearch();
                },
              ),
              ActionChip(
                label: const Text('Database Systems'),
                onPressed: () {
                  _searchCtrl.text = 'Database Systems';
                  _runSearch();
                },
              ),
            ],
          ),
          const SizedBox(height: 12),
          TextButton(
            onPressed: notifier.browseOfflineFallback,
            child: Text(l10n.previewOfflineCatalog),
          ),
        ],
      ),
    );
  }
}

class _BookCard extends StatelessWidget {
  final BookItem book;
  final bool isFavorite;
  final VoidCallback onToggleFavorite;

  const _BookCard({
    super.key,
    required this.book,
    required this.isFavorite,
    required this.onToggleFavorite,
  });

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final l10n = context.l10n;
    return Card(
      child: Padding(
        padding: const EdgeInsets.all(12),
        child: Row(
          children: [
            ClipRRect(
              borderRadius: BorderRadius.circular(10),
              child: SizedBox(
                width: 52,
                height: 74,
                child: book.coverUrl != null
                    ? Image.network(
                        book.coverUrl!,
                        fit: BoxFit.cover,
                        errorBuilder: (_, _, _) =>
                            const _CoverPlaceholder(key: Key('cover_error')),
                      )
                    : const _CoverPlaceholder(),
              ),
            ),
            const SizedBox(width: 14),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Row(
                    children: [
                      Expanded(
                        child: Text(
                          book.title,
                          maxLines: 2,
                          overflow: TextOverflow.ellipsis,
                          style: theme.textTheme.titleSmall?.copyWith(
                            fontWeight: FontWeight.w700,
                          ),
                        ),
                      ),
                      if (book.isSample) ...[
                        const SizedBox(width: 6),
                        const SampleBadge(),
                      ],
                    ],
                  ),
                  const SizedBox(height: 4),
                  Text(
                    book.author,
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    style: theme.textTheme.bodySmall?.copyWith(
                      color: theme.colorScheme.onSurfaceVariant,
                    ),
                  ),
                  if (book.firstPublishYear != null) ...[
                    const SizedBox(height: 2),
                    Text(
                      l10n.publishedYear(book.firstPublishYear!),
                      style: theme.textTheme.labelSmall?.copyWith(
                        color: theme.colorScheme.onSurfaceVariant,
                      ),
                    ),
                  ],
                ],
              ),
            ),
            IconButton(
              icon: Icon(
                isFavorite
                    ? Icons.favorite_rounded
                    : Icons.favorite_border_rounded,
                color: isFavorite ? AppColors.rose : null,
              ),
              onPressed: onToggleFavorite,
            ),
          ],
        ),
      ),
    );
  }
}

class _CoverPlaceholder extends StatelessWidget {
  const _CoverPlaceholder({super.key});
  @override
  Widget build(BuildContext context) {
    return Container(
      color: AppColors.indigo.withValues(alpha: 0.18),
      child: const Center(
        child: Icon(Icons.book_rounded, color: AppColors.indigo, size: 24),
      ),
    );
  }
}
