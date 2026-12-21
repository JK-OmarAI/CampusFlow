import 'package:campusflow/providers/library_provider.dart';
import 'package:campusflow/providers/storage_provider.dart';
import 'package:campusflow/services/library_api_service.dart';
import 'package:dio/dio.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:shared_preferences/shared_preferences.dart';

void main() {
  test('Dio differentiates offline, timeout and HTTP failures', () async {
    for (final entry in {
      DioExceptionType.connectionError: LibrarySearchStatus.networkError,
      DioExceptionType.receiveTimeout: LibrarySearchStatus.timeout,
      DioExceptionType.badResponse: LibrarySearchStatus.serverError,
    }.entries) {
      final dio = Dio();
      dio.interceptors.add(
        InterceptorsWrapper(
          onRequest: (options, handler) {
            handler.reject(
              DioException(
                requestOptions: options,
                type: entry.key,
                response: entry.key == DioExceptionType.badResponse
                    ? Response(requestOptions: options, statusCode: 503)
                    : null,
              ),
            );
          },
        ),
      );
      final result = await LibraryApiService(dio: dio).searchBooks('dart');
      expect(result.status, entry.value);
    }
  });
  test(
    'Failed next page keeps results and retries the same page once',
    () async {
      SharedPreferences.setMockInitialValues({});
      final prefs = await SharedPreferences.getInstance();
      final pages = <int>[];
      final dio = Dio();
      dio.interceptors.add(
        InterceptorsWrapper(
          onRequest: (options, handler) {
            final page = options.queryParameters['page'] as int;
            pages.add(page);
            if (pages.length == 2) {
              handler.reject(
                DioException(
                  requestOptions: options,
                  type: DioExceptionType.connectionError,
                ),
              );
              return;
            }
            handler.resolve(
              Response(
                requestOptions: options,
                data: <String, dynamic>{
                  'numFound': 21,
                  'docs': [
                    for (final id
                        in page == 1 ? List.generate(20, (i) => i) : [19, 20])
                      {'key': 'book$id', 'title': 'Title $id'},
                  ],
                },
              ),
            );
          },
        ),
      );
      final c = ProviderContainer(
        overrides: [
          sharedPreferencesProvider.overrideWithValue(prefs),
          libraryApiServiceProvider.overrideWithValue(
            LibraryApiService(dio: dio),
          ),
        ],
      );
      addTearDown(c.dispose);
      final notifier = c.read(libraryProvider.notifier);
      await notifier.search('books');
      expect(c.read(libraryProvider).hasMore, isTrue);
      await Future.wait([notifier.loadMore(), notifier.loadMore()]);
      expect(c.read(libraryProvider).results.length, 20);
      expect(c.read(libraryProvider).error, LibrarySearchStatus.networkError);
      await notifier.retry();
      await notifier.loadMore();
      expect(pages, [1, 2, 2]);
      expect(c.read(libraryProvider).results.length, 21);
      expect(c.read(libraryProvider).hasMore, isFalse);
      expect(c.read(libraryProvider).error, isNull);
    },
  );
}
