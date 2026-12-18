import 'package:flutter/material.dart';
import 'package:flutter/services.dart';

import '../core/app_colors.dart';
import '../core/app_theme.dart';
import '../widgets/home_hero.dart';
import '../widgets/prayer_status_card.dart';
import 'learning_screen.dart';
import 'prayer_reminder_screen.dart';
import 'qibla_screen.dart';
import 'quran_screen.dart';
import 'service_catalog.dart';
import 'services_screen.dart';
import 'settings_screen.dart';

class HomeScreen extends StatelessWidget {
  const HomeScreen({super.key});

  void _open(BuildContext context, Widget page) {
    Navigator.push(context, MaterialPageRoute(builder: (_) => page));
  }

  @override
  Widget build(BuildContext context) {
    // ছবির ওপর স্ট্যাটাস বারের আইকন সাদা ও পটভূমি স্বচ্ছ
    return AnnotatedRegion<SystemUiOverlayStyle>(
      value: SystemUiOverlayStyle.light.copyWith(statusBarColor: Colors.transparent),
      child: Scaffold(
      floatingActionButton: FloatingActionButton.small(
        tooltip: 'ডার্ক / লাইট মোড',
        backgroundColor: AppColors.primaryGreen,
        foregroundColor: Colors.white,
        onPressed: () => ThemeController.set(isDarkTheme(context) ? ThemeMode.light : ThemeMode.dark),
        child: Icon(isDarkTheme(context) ? Icons.light_mode_rounded : Icons.dark_mode_rounded),
      ),
      body: Column(
        children: [
          Expanded(
            child: SingleChildScrollView(
              child: Column(
                children: [
                  HomeHero(
                    onMenu: () => Navigator.push(
                      context,
                      MaterialPageRoute(builder: (_) => const ServicesScreen()),
                    ),
                    onBell: () => Navigator.push(
                      context,
                      MaterialPageRoute(builder: (_) => const PrayerReminderScreen()),
                    ),
                    actions: [
                      HomeHeroAction('কুরআন', 'তিলাওয়াত করুন', Icons.menu_book_rounded,
                          () => _open(context, const QuranScreen())),
                      HomeHeroAction('নামাজ', 'নামাজের নিয়ম', Icons.mosque_rounded,
                          () => _open(context, const LearningScreen())),
                      HomeHeroAction('কিবলা', 'কিবলা নির্ণয়', Icons.explore_rounded,
                          () => _open(context, const QiblaScreen())),
                      HomeHeroAction('সেটিংস', 'অ্যাপ সেটিংস', Icons.settings_rounded,
                          () => _open(context, const SettingsScreen())),
                    ],
                  ),
                  const PrayerStatusCard(showHeader: false),
                  const _Services(),
                  const SizedBox(height: 64),
                ],
              ),
            ),
          ),
          const SafeArea(
            top: false,
            child: Padding(
              padding: EdgeInsets.only(top: 4, bottom: 10),
              child: Text(
                'Powered By Hasan',
                style: TextStyle(fontSize: 12, letterSpacing: 0.6, color: AppColors.subtle),
              ),
            ),
          ),
        ],
      ),
      ),
    );
  }
}

/// হোমের নিচের অংশ: প্রধান সেবার বড় কার্ড, তারপর অংশ ধরে সব সেবার কার্ড।
class _Services extends StatelessWidget {
  const _Services();

  @override
  Widget build(BuildContext context) {
    final sections = buildServiceSections();
    final featured = [
      for (final s in sections)
        for (final i in s.items)
          if (i.featured) i,
    ];

    final featuredRows = <Widget>[];
    for (var i = 0; i < featured.length; i += 2) {
      final a = featured[i];
      final b = i + 1 < featured.length ? featured[i + 1] : null;
      featuredRows.add(
        Padding(
          padding: const EdgeInsets.only(bottom: 12),
          child: IntrinsicHeight(
            child: Row(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                Expanded(child: FeatureCard(item: a)),
                const SizedBox(width: 12),
                Expanded(child: b == null ? const SizedBox() : FeatureCard(item: b)),
              ],
            ),
          ),
        ),
      );
    }

    return Padding(
      padding: const EdgeInsets.fromLTRB(16, 18, 16, 0),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          ...featuredRows,
          for (final s in sections) ...[
            if (s.items.any((i) => !i.featured)) ...[
              ServiceSectionHeader(title: s.title, color: s.color),
              ServiceGrid(items: [for (final i in s.items) if (!i.featured) i]),
            ],
          ],
        ],
      ),
    );
  }
}
