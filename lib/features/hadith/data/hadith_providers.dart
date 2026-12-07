import 'dart:io';

import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:path/path.dart' as p;

import '../../../features/mushaf/mushaf_providers.dart';
import 'hadith_api_service.dart';
import 'hadith_database.dart';
import 'hadith_download_service.dart';

final hadithDatabaseProvider = Provider<HadithDatabase>((ref) {
  final root = ref.watch(packRootProvider);
  final directory = Directory(p.join(root.path, 'hadith'));
  directory.createSync(recursive: true);

  final database = HadithDatabase.open(
    File(p.join(directory.path, 'hadith.db')),
  );

  ref.onDispose(database.close);
  return database;
});

final hadithApiServiceProvider = Provider<HadithApiService>((ref) {
  final service = HadithApiService(database: ref.watch(hadithDatabaseProvider));

  ref.onDispose(service.close);
  return service;
});

final hadithBooksStreamProvider = StreamProvider<List<HadithBookRow>>((ref) {
  final database = ref.watch(hadithDatabaseProvider);
  return database.select(database.hadithBooks).watch();
});

final hadithDownloadServiceProvider = Provider<HadithDownloadService>((ref) {
  return HadithDownloadService(
    database: ref.watch(hadithDatabaseProvider),
    apiService: ref.watch(hadithApiServiceProvider),
  );
});
