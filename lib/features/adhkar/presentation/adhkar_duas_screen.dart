
import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';

import '../../../core/theme/interface_style.dart';

class AdhkarDuasScreen extends StatelessWidget {
  const AdhkarDuasScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final look = context.look;
    final isArabic =
        Localizations.localeOf(context).languageCode == 'ar';

    final sections = [
      (
        id: 'quran_duas',
        icon: Icons.menu_book_outlined,
        title: isArabic ? 'أدعية القرآن' : 'Quranic Duas',
        description: isArabic
            ? 'الأدعية الواردة في آيات القرآن الكريم'
            : 'Supplications from the Holy Quran',
      ),
      (
        id: 'prophets_duas',
        icon: Icons.volunteer_activism_outlined,
        title: isArabic ? 'أدعية الأنبياء' : 'Prophets’ Duas',
        description: isArabic
            ? 'أدعية الأنبياء الواردة في القرآن'
            : 'Supplications of the Prophets',
      ),
      (
        id: 'prophetic_duas',
        icon: Icons.auto_awesome_outlined,
        title: isArabic ? 'الأدعية النبوية' : 'Prophetic Duas',
        description: isArabic
            ? 'أدعية ثابتة عن النبي ﷺ'
            : 'Authentic supplications from the Prophet ﷺ',
      ),
      (
        id: 'occasions_duas',
        icon: Icons.favorite_outline,
        title: isArabic ? 'أدعية الأحوال والحاجات' : 'Duas for Life Situations',
        description: isArabic
            ? 'أدعية الكرب والشفاء والسفر وغيرها'
            : 'Supplications for different situations and needs',
      ),
    ];

    return Scaffold(
      backgroundColor: look.bg,
      appBar: AppBar(
        backgroundColor: look.bg,
        foregroundColor: look.ink,
        elevation: 0,
        title: Text(
          isArabic ? 'الأدعية' : 'Duas',
          style: const TextStyle(fontWeight: FontWeight.bold),
        ),
      ),
      body: SafeArea(
        child: ListView(
          padding: const EdgeInsets.all(16),
          children: [
            Container(
              padding: const EdgeInsets.all(18),
              decoration: BoxDecoration(
                color: look.surface,
                borderRadius: BorderRadius.circular(look.radius),
                border: Border.all(color: look.line),
              ),
              child: Row(
                children: [
                  Icon(
                    Icons.volunteer_activism_outlined,
                    size: 32,
                    color: look.gold,
                  ),
                  const SizedBox(width: 14),
                  Expanded(
                    child: Text(
                      isArabic
                          ? 'أدعية من القرآن الكريم والسنة النبوية، مع بيان مصادرها ومراجعها.'
                          : 'Supplications from the Quran and Sunnah, with their references and sources.',
                      style: TextStyle(
                        color: look.ink,
                        height: 1.6,
                      ),
                    ),
                  ),
                ],
              ),
            ),
            const SizedBox(height: 20),
            for (final section in sections) ...[
              Card(
                color: look.surface,
                elevation: 0,
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(look.radius),
                  side: BorderSide(color: look.line),
                ),
                child: ListTile(
                  onTap: () => context.push(
                    '/adhkar/category/${section.id}',
                  ),
                  contentPadding: const EdgeInsets.symmetric(
                    horizontal: 16,
                    vertical: 10,
                  ),
                  leading: Icon(
                    section.icon,
                    color: look.accent,
                    size: 28,
                  ),
                  title: Text(
                    section.title,
                    style: TextStyle(
                      color: look.ink,
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                  subtitle: Text(
                    section.description,
                    style: TextStyle(color: look.sub),
                  ),
                  trailing: Icon(
                    Icons.chevron_right,
                    color: look.sub,
                  ),
                ),
              ),
              const SizedBox(height: 8),
            ],
          ],
        ),
      ),
    );
  }
}
