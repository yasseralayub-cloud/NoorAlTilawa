import 'package:flutter_test/flutter_test.dart';
import 'package:tibyan/features/adhkar/data/adhkar_content.dart';
import 'package:tibyan/features/adhkar/data/adhkar_source.dart';

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  test('loads and validates the complete adhkar content', () async {
    final catalog = await AdhkarSourceCatalog.load();

    expect(catalog.sources, hasLength(9));

    final sources = {
      for (final source in catalog.sources) source.id: source.type,
    };

    final content = await AdhkarContent.load(sources: sources);

    expect(content.version, greaterThanOrEqualTo(1));
    expect(content.categories, hasLength(10));
    expect(content.items, hasLength(126));

    final categoryIds = content.categories.map((c) => c.id).toSet();

    for (final item in content.items) {
      expect(categoryIds, contains(item.categoryId));
      expect(item.id, isNotEmpty);
      expect(item.text, isNotEmpty);
      expect(item.references, isNotEmpty);
    }
  });
}
