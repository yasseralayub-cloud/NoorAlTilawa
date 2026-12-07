import 'dart:convert';

import 'package:drift/native.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:http/http.dart' as http;
import 'package:http/testing.dart';
import 'package:tibyan/features/hadith/data/hadith_api_service.dart';
import 'package:tibyan/features/hadith/data/hadith_database.dart';
import 'package:tibyan/features/hadith/data/hadith_download_service.dart';

Map<String, dynamic> _pagePayload(int page) {
  return {
    'book': {
      'slug': 'testbook',
      'name': 'Test Book',
      'arabicName': 'كتاب تجريبي',
      'hadithCount': 2,
    },
    'page': page,
    'perPage': 1,
    'total': 2,
    'totalPages': 2,
    'hadiths': [
      {
        'id': 100 + page,
        'hadithNumber': '$page',
        'chapterId': '1',
        'bookSlug': 'testbook',
        'arabic': {'hadith': 'نص الحديث رقم $page', 'heading': 'عنوان الحديث'},
        'english': {
          'hadith': 'Hadith text $page',
          'heading': 'Hadith heading',
          'narrator': 'Narrator',
        },
        'chapter': {
          'number': '1',
          'arabic': 'باب تجريبي',
          'english': 'Test chapter',
        },
        'grading': 'صحيح',
        'source': 'Test source',
      },
    ],
  };
}

void main() {
  late HadithDatabase database;

  setUp(() {
    database = HadithDatabase(NativeDatabase.memory());
  });

  tearDown(() async {
    await database.close();
  });

  group('Hadith API service', () {
    test('fetchPage reads online data without saving it', () async {
      final client = MockClient((request) async {
        expect(request.url.path, endsWith('/testbook/page-001.json'));
        return http.Response.bytes(
          utf8.encode(jsonEncode(_pagePayload(1))),
          200,
        );
      });
      addTearDown(client.close);

      final api = HadithApiService(database: database, client: client);

      final result = await api.fetchPage(bookSlug: 'testbook', page: 1);

      expect(result.entries, hasLength(1));
      expect(result.entries.single.arabicHadith, 'نص الحديث رقم 1');
      expect(await database.select(database.hadithEntries).get(), isEmpty);
      expect(await database.select(database.hadithBooks).get(), isEmpty);
      expect(
        await database.select(database.hadithDownloadedPages).get(),
        isEmpty,
      );
    });

    test(
      'downloadPage saves hadiths and records the downloaded page',
      () async {
        final client = MockClient((request) async {
          return http.Response.bytes(
            utf8.encode(jsonEncode(_pagePayload(1))),
            200,
          );
        });
        addTearDown(client.close);

        final api = HadithApiService(database: database, client: client);

        final result = await api.downloadPage(bookSlug: 'testbook', page: 1);

        expect(result.receivedCount, 1);
        expect(result.downloadedCount, 1);
        expect(result.downloadedPages, {1});
        expect(result.isComplete, isFalse);

        final entries = await database.select(database.hadithEntries).get();
        expect(entries, hasLength(1));
        expect(entries.single.arabicHadith, 'نص الحديث رقم 1');

        final pages = await database
            .select(database.hadithDownloadedPages)
            .get();
        expect(pages, hasLength(1));
        expect(pages.single.pageNumber, 1);
        expect(pages.single.hadithCount, 1);

        final books = await database.select(database.hadithBooks).get();
        expect(books.single.downloadedCount, 1);
        expect(books.single.downloadStatus, 'downloading');
      },
    );

    test(
      'downloadBook resumes without requesting an already saved page',
      () async {
        final requestedPages = <int>[];

        final client = MockClient((request) async {
          final match = RegExp(r'page-(\d+)\.json')
              .firstMatch(request.url.path);
          final page = int.parse(match!.group(1)!);
          requestedPages.add(page);

          return http.Response.bytes(
            utf8.encode(jsonEncode(_pagePayload(page))),
            200,
          );
        });
        addTearDown(client.close);

        final api = HadithApiService(database: database, client: client);

        // Simulate a page downloaded before the app was closed.
        await api.downloadPage(bookSlug: 'testbook', page: 1);

        expect(requestedPages, [1]);

        final downloader = HadithDownloadService(
          database: database,
          apiService: api,
        );

        final completed = await downloader.downloadBook('testbook');

        expect(completed, isTrue);
        expect(requestedPages, [1, 2]);

        final entries = await database.select(database.hadithEntries).get();
        expect(entries, hasLength(2));

        final pages = await database
            .select(database.hadithDownloadedPages)
            .get();
        expect(pages.map((page) => page.pageNumber).toSet(), {1, 2});

        final book = (await database.select(database.hadithBooks).get()).single;
        expect(book.downloadedCount, 2);
        expect(book.downloadStatus, 'completed');
        expect(book.downloadedAt, isNotNull);
      },
    );
  });
}
