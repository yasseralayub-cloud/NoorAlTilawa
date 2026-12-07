import 'dart:io';

import 'package:drift/drift.dart';
import 'package:drift/native.dart';

part 'hadith_database.g.dart';

@DataClassName('HadithBookRow')
class HadithBooks extends Table {
  TextColumn get slug => text()();
  TextColumn get arabicName => text()();
  TextColumn get englishName => text()();
  IntColumn get hadithCount => integer()();
  IntColumn get downloadedCount => integer().withDefault(const Constant(0))();
  IntColumn get lastDownloadedPage => integer().withDefault(const Constant(0))();
  TextColumn get downloadStatus =>
      text().withDefault(const Constant('notDownloaded'))();
  DateTimeColumn get downloadedAt => dateTime().nullable()();

  @override
  Set<Column> get primaryKey => {slug};
}

@DataClassName('HadithEntryRow')
class HadithEntries extends Table {
  TextColumn get bookSlug => text()();
  TextColumn get hadithNumber => text()();
  IntColumn get hadithId => integer()();
  IntColumn get pageNumber => integer()();
  TextColumn get chapterId => text().nullable()();
  IntColumn get chapterNumber => integer().nullable()();
  TextColumn get chapterArabic => text().nullable()();
  TextColumn get chapterEnglish => text().nullable()();
  TextColumn get arabicHeading => text().nullable()();
  TextColumn get arabicHadith => text()();
  TextColumn get englishHeading => text().nullable()();
  TextColumn get englishHadith => text().nullable()();
  TextColumn get narrator => text().nullable()();
  TextColumn get grading => text().nullable()();
  TextColumn get source => text().nullable()();

  @override
  Set<Column> get primaryKey => {bookSlug, hadithId};
}

@DataClassName('HadithDownloadedPageRow')
class HadithDownloadedPages extends Table {
  TextColumn get bookSlug => text()();
  IntColumn get pageNumber => integer()();
  IntColumn get hadithCount => integer()();

  @override
  Set<Column> get primaryKey => {bookSlug, pageNumber};
}

@DriftDatabase(tables: [
  HadithBooks,
  HadithEntries,
  HadithDownloadedPages,
])
class HadithDatabase extends _$HadithDatabase {
  HadithDatabase(super.executor);

  HadithDatabase.open(File file)
      : super(NativeDatabase.createInBackground(file));

  @override
  int get schemaVersion => 4;

  @override
  MigrationStrategy get migration => MigrationStrategy(
        onCreate: (m) async {
          await m.createAll();
        },
        onUpgrade: (m, from, to) async {
          if (from < 2) {
            await m.createTable(hadithDownloadedPages);
          }
          if (from < 3) {
            await customStatement('DELETE FROM hadith_downloaded_pages');
            await customStatement('''
              UPDATE hadith_books
              SET downloaded_count = (
                SELECT COUNT(*)
                FROM hadith_entries
                WHERE hadith_entries.book_slug = hadith_books.slug
              ),
              last_downloaded_page = 0,
              download_status = CASE
                WHEN EXISTS (
                  SELECT 1 FROM hadith_entries
                  WHERE hadith_entries.book_slug = hadith_books.slug
                ) THEN 'paused'
                ELSE 'notDownloaded'
              END,
              downloaded_at = NULL
            ''');
          }
          if (from < 4) {
            await customStatement("""
              CREATE TABLE hadith_entries_new (
                book_slug TEXT NOT NULL,
                hadith_number TEXT NOT NULL,
                hadith_id INTEGER NOT NULL,
                page_number INTEGER NOT NULL,
                chapter_id TEXT,
                chapter_number INTEGER,
                chapter_arabic TEXT,
                chapter_english TEXT,
                arabic_heading TEXT,
                arabic_hadith TEXT NOT NULL,
                english_heading TEXT,
                english_hadith TEXT,
                narrator TEXT,
                grading TEXT,
                source TEXT,
                PRIMARY KEY (book_slug, hadith_id)
              )
            """);
            await customStatement("""
              INSERT INTO hadith_entries_new (
                book_slug, hadith_number, hadith_id, page_number,
                chapter_id, chapter_number, chapter_arabic, chapter_english,
                arabic_heading, arabic_hadith, english_heading, english_hadith,
                narrator, grading, source
              )
              SELECT
                book_slug, hadith_number,
                CASE WHEN hadith_id > 0 THEN hadith_id ELSE -rowid END,
                page_number, chapter_id, chapter_number, chapter_arabic,
                chapter_english, arabic_heading, arabic_hadith,
                english_heading, english_hadith, narrator, grading, source
              FROM hadith_entries
            """);
            await customStatement('DROP TABLE hadith_entries');
            await customStatement(
              'ALTER TABLE hadith_entries_new RENAME TO hadith_entries',
            );
          }
        },
      );
}