import 'package:flutter/material.dart';

import '../core/app_colors.dart';
import '../core/app_theme.dart';
import '../core/constants.dart';
import '../widgets/prayer_status_card.dart';
import '../widgets/qibla_compass.dart';
import 'qibla_screen.dart';
import 'service_catalog.dart';

class HomeScreen extends StatelessWidget {
  const HomeScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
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
                  const _Header(),
                  const PrayerStatusCard(),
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
                style: TextStyle(fontSize: 12, letterSpacing: 0.6, color: Colors.black45),
              ),
            ),
          ),
        ],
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

class _Header extends StatelessWidget {
  const _Header();

  @override
  Widget build(BuildContext context) {
    return Container(
      width: double.infinity,
      padding: EdgeInsets.fromLTRB(20, MediaQuery.of(context).padding.top + 24, 20, 28),
      decoration: const BoxDecoration(
        gradient: LinearGradient(
          begin: Alignment.topCenter,
          end: Alignment.bottomCenter,
          colors: [AppColors.darkGreen, AppColors.primaryGreen],
        ),
        borderRadius: BorderRadius.only(
          bottomLeft: Radius.circular(32),
          bottomRight: Radius.circular(32),
        ),
      ),
      child: Column(
        children: [
          const Text(
            AppConstants.bismillah,
            style: TextStyle(color: AppColors.gold, fontSize: 20),
          ),
          const SizedBox(height: 14),

          // --- নতুন স্পষ্ট ও প্রিমিয়াম লোগো ডিজাইন ---
          Row(
            mainAxisAlignment: MainAxisAlignment.center,
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Container(
                decoration: BoxDecoration(
                  borderRadius: BorderRadius.circular(24),
                  border: Border.all(color: AppColors.gold, width: 2), // গোল্ডেন বর্ডার
                  boxShadow: [
                    BoxShadow(
                      color: Colors.black.withOpacity(0.3),
                      blurRadius: 12,
                      offset: const Offset(0, 6),
                    ),
                  ],
                ),
                child: ClipRRect(
                  borderRadius: BorderRadius.circular(22),
                  child: Image.asset(
                    'assets/images/home_header.png',
                    width: 110,
                    height: 110,
                    fit: BoxFit.cover,
                    filterQuality: FilterQuality.high, // সর্বোচ্চ হাই-রেজোলিউশন শার্পনেস
                  ),
                ),
              ),
              const SizedBox(width: 18),
              GestureDetector(
                onTap: () => Navigator.push(
                  context,
                  MaterialPageRoute(builder: (_) => const QiblaScreen()),
                ),
                child: const QiblaCompass(size: 110, compact: true),
              ),
            ],
          ),

          const SizedBox(height: 12),
          const Text(
            AppConstants.appName,
            style: TextStyle(color: Colors.white, fontSize: 30, fontWeight: FontWeight.bold),
          ),
          const SizedBox(height: 6),
          const Text(
            AppConstants.tagline,
            textAlign: TextAlign.center,
            style: TextStyle(color: Colors.white70, fontSize: 15),
          ),
        ],
      ),
    );
  }
}
