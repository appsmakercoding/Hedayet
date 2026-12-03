import 'package:flutter/material.dart';

import '../core/app_colors.dart';
import '../core/app_theme.dart';
import '../services/location_service.dart';
import 'amol_screen.dart';
import 'bookmarks_screen.dart';
import 'calendar_screen.dart';
import 'hadith_screen.dart';
import 'islamic_library_screen.dart';
import 'khatam_screen.dart';
import 'learning_screen.dart';
import 'my_mosque_screen.dart';
import 'prayer_reminder_screen.dart';
import 'qaza_screen.dart';
import 'qibla_screen.dart';
import 'quran_screen.dart';
import 'roza_screen.dart';
import 'sadaqa_screen.dart';
import 'search_screen.dart';
import 'settings_screen.dart';
import 'surah_list_screen.dart';
import 'tasbih_screen.dart';
import 'web_screen.dart';
import 'zakat_screen.dart';

const List<String> _mapHosts = ['google.com', 'gstatic.com', 'googleapis.com', 'googleusercontent.com', 'ggpht.com'];

Widget _mosqueFinder() {
  final loc = LocationService.current.value;
  final url =
      'https://www.google.com/maps/search/mosque/@${loc.lat.toStringAsFixed(5)},${loc.lon.toStringAsFixed(5)},15z?hl=bn';
  return WebScreen(title: 'মসজিদ খুঁজি', url: url, allowedHosts: _mapHosts);
}

/// একটি সেবা। [featured] সত্য হলে হোমে বড় কার্ড হিসেবে দেখায়।
class ServiceItem {
  final String label;
  final IconData icon;
  final Color color;
  final Widget Function() page;
  final String? subtitle;
  final bool featured;
  const ServiceItem(this.label, this.icon, this.color, this.page, {this.subtitle, this.featured = false});
}

class ServiceSection {
  final String title;
  final Color color;
  final List<ServiceItem> items;
  const ServiceSection(this.title, this.color, this.items);
}

void openService(BuildContext context, ServiceItem item) {
  Navigator.push(context, MaterialPageRoute(builder: (_) => item.page()));
}

/// অ্যাপের সব সেবা, অংশ অনুযায়ী সাজানো। হোম পেজ ও "সকল সেবা" পাতা এটিই ব্যবহার করে।
List<ServiceSection> buildServiceSections() {
  return [
    ServiceSection('ইলম ও আমল', Colors.green, [
      ServiceItem(
        'কুরআন',
        Icons.menu_book_rounded,
        Colors.green.shade700,
        () => const QuranScreen(),
        subtitle: 'আরবি, বাংলা অর্থ ও তিলাওয়াত',
        featured: true,
      ),
      ServiceItem(
        'হাদিস',
        Icons.library_books_rounded,
        Colors.blue.shade700,
        () => const HadithScreen(),
        subtitle: 'সহীহ বুখারী, আরবি ও বাংলা',
        featured: true,
      ),
      ServiceItem(
        'অনুসন্ধান',
        Icons.search_rounded,
        Colors.purple.shade600,
        () => const SearchScreen(),
        subtitle: 'দ্রুত খুঁজে নিন',
        featured: true,
      ),
      ServiceItem('নামাজ শিক্ষা', Icons.school_rounded, Colors.teal.shade600, () => const LearningScreen()),
      ServiceItem(
        'ছোট সূরা',
        Icons.auto_stories_rounded,
        Colors.lightGreen.shade700,
        () => SurahListScreen(
          title: 'ছোট সূরা (আমপারা)',
          subtitle: '৭৮ থেকে ১১৪ নম্বর সূরা',
          numbers: [for (var n = 78; n <= 114; n++) n],
        ),
      ),
      ServiceItem(
        'জনপ্রিয় সূরা',
        Icons.star_rounded,
        Colors.amber.shade700,
        () => const SurahListScreen(
          title: 'জনপ্রিয় সূরা',
          subtitle: 'ফাতিহা, কাহফ, সাজদাহ, ইয়াসীন, রহমান, ওয়াকিআ, জুমুআ, মুলক ও শেষ তিন সূরা',
          numbers: [1, 18, 32, 36, 55, 56, 62, 67, 112, 113, 114],
        ),
      ),
      ServiceItem('ইসলামি লাইব্রেরি', Icons.local_library_rounded, Colors.pink.shade400, () => const IslamicLibraryScreen()),
      ServiceItem('ইসলামি কুইজ', Icons.quiz_rounded, Colors.deepOrange.shade500, () => const QuizScreen()),
      ServiceItem('বুকমার্ক', Icons.bookmark_rounded, Colors.orange.shade700, () => const BookmarksScreen()),
    ]),
    ServiceSection('আমল ও হিসাব', Colors.teal, [
      ServiceItem('আমল ট্র্যাকার', Icons.checklist_rounded, Colors.cyan.shade700, () => const AmolScreen()),
      ServiceItem('খতম প্ল্যানার', Icons.flag_rounded, Colors.green.shade600, () => const KhatamScreen()),
      ServiceItem('তাসবীহ', Icons.touch_app_rounded, Colors.teal.shade700, () => const TasbihScreen()),
      ServiceItem('কাযা নামাজ', Icons.event_repeat_rounded, Colors.brown.shade500, () => const QazaScreen()),
      ServiceItem('সদকার খাতা', Icons.savings_rounded, Colors.pink.shade500, () => const SadaqaScreen()),
      ServiceItem('যাকাত ও ফিতরা', Icons.volunteer_activism_rounded, Colors.green.shade800, () => const ZakatScreen()),
    ]),
    ServiceSection('নামাজ ও রোযা', Colors.orange, [
      ServiceItem(
        'নামাজ রিমাইন্ডার',
        Icons.access_time_filled_rounded,
        Colors.amber.shade800,
        () => const PrayerReminderScreen(),
        subtitle: 'আজানের সময় নিজে ঠিক করুন',
        featured: true,
      ),
      ServiceItem('কিবলা', Icons.explore_rounded, Colors.indigo.shade500, () => const QiblaScreen()),
      ServiceItem('রোযা: সেহরি-ইফতার', Icons.nights_stay_rounded, Colors.deepPurple.shade400, () => const RozaScreen()),
      ServiceItem('মসজিদ খুঁজি', Icons.place_rounded, Colors.red.shade400, _mosqueFinder),
      ServiceItem('আমার মসজিদ', Icons.home_work_rounded, Colors.brown.shade400, () => const MyMosqueScreen()),
    ]),
    ServiceSection('আরও', Colors.purple, [
      ServiceItem(
        'ক্যালেন্ডার',
        Icons.calendar_month_rounded,
        Colors.deepOrange.shade400,
        () => const CalendarScreen(),
      ),
      ServiceItem('সেটিংস', Icons.settings_rounded, Colors.blueGrey.shade600, () => const SettingsScreen()),
    ]),
  ];
}

/// সেকশনের শিরোনাম (রঙিন দাগসহ)।
class ServiceSectionHeader extends StatelessWidget {
  final String title;
  final Color color;
  const ServiceSectionHeader({super.key, required this.title, required this.color});

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.fromLTRB(2, 18, 2, 10),
      child: Row(
        children: [
          Container(
            width: 5,
            height: 22,
            decoration: BoxDecoration(color: color, borderRadius: BorderRadius.circular(4)),
          ),
          const SizedBox(width: 8),
          Text(
            title,
            style: const TextStyle(fontSize: 18, fontWeight: FontWeight.bold, color: AppColors.accent),
          ),
        ],
      ),
    );
  }
}

/// ছোট সুন্দর কার্ড: রঙিন আইকন বক্স ও নিচে নাম।
class ServiceTile extends StatelessWidget {
  final ServiceItem item;
  const ServiceTile({super.key, required this.item});

  @override
  Widget build(BuildContext context) {
    final dark = isDarkTheme(context);
    final c = item.color;
    return InkWell(
      onTap: () => openService(context, item),
      borderRadius: BorderRadius.circular(20),
      child: Ink(
        decoration: BoxDecoration(
          color: dark ? null : Color.alphaBlend(c.withOpacity(0.07), Colors.white),
          gradient: dark
              ? const LinearGradient(
                  begin: Alignment.topLeft,
                  end: Alignment.bottomRight,
                  colors: [Color(0xFF16402F), Color(0xFF0B2A1D)],
                )
              : null,
          border: Border.all(color: dark ? AppColors.gold.withOpacity(0.3) : c.withOpacity(0.18)),
          borderRadius: BorderRadius.circular(20),
          boxShadow: [
            BoxShadow(
              color: Colors.black.withOpacity(dark ? 0.2 : 0.06),
              blurRadius: 10,
              offset: const Offset(0, 4),
            ),
          ],
        ),
        child: Padding(
          padding: const EdgeInsets.fromLTRB(6, 14, 6, 12),
          child: Column(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              Container(
                width: 50,
                height: 50,
                decoration: BoxDecoration(
                  borderRadius: BorderRadius.circular(16),
                  gradient: LinearGradient(
                    begin: Alignment.topLeft,
                    end: Alignment.bottomRight,
                    colors: [c.withOpacity(0.8), c],
                  ),
                  boxShadow: [
                    BoxShadow(color: c.withOpacity(0.35), blurRadius: 8, offset: const Offset(0, 4)),
                  ],
                ),
                child: Icon(item.icon, color: Colors.white, size: 27),
              ),
              const SizedBox(height: 10),
              Text(
                item.label,
                textAlign: TextAlign.center,
                maxLines: 2,
                overflow: TextOverflow.ellipsis,
                style: TextStyle(
                  fontSize: 12.5,
                  height: 1.3,
                  fontWeight: FontWeight.w700,
                  color: dark ? Colors.white : Colors.black87,
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

/// প্রতি সারিতে তিনটি কার্ড; লেখা বড় করলেও কার্ডের উচ্চতা নিজে বাড়ে।
class ServiceGrid extends StatelessWidget {
  final List<ServiceItem> items;
  const ServiceGrid({super.key, required this.items});

  @override
  Widget build(BuildContext context) {
    const perRow = 3;
    final rows = <Widget>[];
    for (var i = 0; i < items.length; i += perRow) {
      final chunk = items.skip(i).take(perRow).toList();
      rows.add(
        Padding(
          padding: const EdgeInsets.only(bottom: 10),
          child: IntrinsicHeight(
            child: Row(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                for (var j = 0; j < perRow; j++) ...[
                  if (j > 0) const SizedBox(width: 10),
                  Expanded(child: j < chunk.length ? ServiceTile(item: chunk[j]) : const SizedBox()),
                ],
              ],
            ),
          ),
        ),
      );
    }
    return Column(children: rows);
  }
}

/// বড় রঙিন কার্ড (কুরআন, হাদিস ইত্যাদি প্রধান সেবার জন্য)।
class FeatureCard extends StatelessWidget {
  final ServiceItem item;
  const FeatureCard({super.key, required this.item});

  @override
  Widget build(BuildContext context) {
    final base = item.color;
    final deep = Color.lerp(base, Colors.black, 0.38)!;
    return InkWell(
      onTap: () => openService(context, item),
      borderRadius: BorderRadius.circular(22),
      child: Ink(
        decoration: BoxDecoration(
          borderRadius: BorderRadius.circular(22),
          gradient: LinearGradient(
            begin: Alignment.topLeft,
            end: Alignment.bottomRight,
            colors: [base, deep],
          ),
          boxShadow: [
            BoxShadow(color: base.withOpacity(0.35), blurRadius: 14, offset: const Offset(0, 6)),
          ],
        ),
        child: ClipRRect(
          borderRadius: BorderRadius.circular(22),
          child: Stack(
            children: [
              Positioned(
                right: -16,
                bottom: -16,
                child: Icon(item.icon, size: 100, color: Colors.white.withOpacity(0.14)),
              ),
              ConstrainedBox(
                constraints: const BoxConstraints(minHeight: 124),
                child: Padding(
                  padding: const EdgeInsets.all(14),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Container(
                        padding: const EdgeInsets.all(8),
                        decoration: BoxDecoration(
                          color: Colors.white.withOpacity(0.2),
                          borderRadius: BorderRadius.circular(14),
                        ),
                        child: Icon(item.icon, color: Colors.white, size: 24),
                      ),
                      const SizedBox(height: 12),
                      Text(
                        item.label,
                        style: const TextStyle(color: Colors.white, fontSize: 16.5, fontWeight: FontWeight.bold),
                      ),
                      if (item.subtitle != null) ...[
                        const SizedBox(height: 3),
                        Text(
                          item.subtitle!,
                          style: const TextStyle(color: Colors.white70, fontSize: 11.5, height: 1.35),
                        ),
                      ],
                    ],
                  ),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
