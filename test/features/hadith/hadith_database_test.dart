import 'dart:io';

import 'package:drift/native.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:sqlite3/sqlite3.dart' show sqlite3;
import 'package:tibyan/features/hadith/data/hadith_database.dart';

Future<File> _createLegacyDatabase(
  Directory directory, {
  required int version,
  required bool hasDownloadedPagesTable,
}) async {
  final file = File('${directory.path}/hadith.db');

  final fresh = HadithDatabase(NativeDatabase(file));
  await fresh.customSelect('SELECT 1').get();
  await fresh.close();

  final raw = sqlite3.open(file.path);
  raw.execute('''
    INSERT INTO hadith_books (
      slug, arabic_name, english_name, hadith_count,
      downloaded_count, last_downloaded_page,
      download_status, downloaded_at
    ) VALUES (
      'tirmidhi', 'جامع الترمذي', 'Jami at-Tirmidhi', 4053,
      99, 7, 'completed', 123456
    )
  ''');
  raw.execute('''
    INSERT INTO hadith_entries (
      book_slug, hadith_number, hadith_id, page_number, arabic_hadith
    ) VALUES (
      'tirmidhi', '1', 15125, 1, 'حديث تجريبي محفوظ'
    )
  ''');

  if (hasDownloadedPagesTable) {
    raw.execute('''
      INSERT INTO hadith_downloaded_pages (
        book_slug, page_number, hadith_count
      ) VALUES ('tirmidhi', 1, 50)
    ''');
  } else {
    raw.execute('DROP TABLE hadith_downloaded_pages');
  }

  raw.execute('PRAGMA user_version = $version');
  raw.close();

  return file;
}

void main() {
  group('Hadith database migrations', () {
    for (final version in [1, 2]) {
      test('preserves hadiths and safely upgrades version $version to 3',
          () async {
        final directory =
            Directory.systemTemp.createTempSync('hadith_migration_');
        addTearDown(() => directory.deleteSync(recursive: true));

        final file = await _createLegacyDatabase(
          directory,
          version: version,
          hasDownloadedPagesTable: version >= 2,
        );

        final db = HadithDatabase(NativeDatabase(file));
        addTearDown(db.close);

        final books = await db.select(db.hadithBooks).get();
        expect(books, hasLength(1));
        expect(books.single.slug, 'tirmidhi');
        expect(books.single.downloadedCount, 1);
        expect(books.single.lastDownloadedPage, 0);
        expect(books.single.downloadStatus, 'paused');
        expect(books.single.downloadedAt, isNull);

        final entries = await db.select(db.hadithEntries).get();
        expect(entries, hasLength(1));
        expect(entries.single.hadithNumber, '1');
        expect(entries.single.arabicHadith, 'حديث تجريبي محفوظ');

        final pages = await db.select(db.hadithDownloadedPages).get();
        expect(pages, isEmpty);

        final schemaVersion =
            await db.customSelect('PRAGMA user_version').getSingle();
        expect(schemaVersion.data.values.single, 3);
      });
    }
  });
}
