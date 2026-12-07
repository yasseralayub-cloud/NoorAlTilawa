
import 'package:drift/drift.dart';

/// الأذكار والأدعية التي أضافها المستخدم إلى مفضلته.
@DataClassName('AdhkarFavoriteRow')
class AdhkarFavorites extends Table {
  @override
  String get tableName => 'adhkar_favorite';

  IntColumn get id => integer().autoIncrement()();

  /// المعرّف الثابت للذكر في ملف المحتوى المحلي.
  TextColumn get itemId => text().unique()();

  IntColumn get sortOrder => integer().withDefault(const Constant(0))();

  DateTimeColumn get addedAt => dateTime().clientDefault(DateTime.now)();
}

/// تقدم المستخدم في قراءة الأذكار والأدعية.
@DataClassName('AdhkarProgressRow')
class AdhkarProgress extends Table {
  @override
  String get tableName => 'adhkar_progress';

  IntColumn get id => integer().autoIncrement()();

  /// المعرّف الثابت للذكر في ملف المحتوى المحلي.
  TextColumn get itemId => text().unique()();

  /// عدد مرات التكرار التي أنجزها المستخدم.
  IntColumn get completedCount => integer().withDefault(const Constant(0))();

  /// آخر وقت تم فيه تحديث التقدم.
  DateTimeColumn get updatedAt => dateTime().clientDefault(DateTime.now)();
}

