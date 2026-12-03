import 'dart:async';

import 'package:flutter/material.dart';

import '../core/app_colors.dart';
import '../core/app_theme.dart';
import '../core/constants.dart';
import '../core/prayer_timeline.dart';
import '../data/prayer_data.dart' show bn;
import '../services/location_service.dart';

String _two(int n) => n < 10 ? '০${bn(n)}' : bn(n);

/// নিকটতম মিনিটে গোল করে ছোট রূপের বাংলা সময়, যেমন "৩:৪৮"।
String _hm(DateTime t) {
  final m = (t.hour * 60 + t.minute + (t.second >= 30 ? 1 : 0)) % 1440;
  final h = m ~/ 60;
  final h12 = h % 12 == 0 ? 12 : h % 12;
  return '${bn(h12)}:${_two(m % 60)}';
}

String _dur(Duration d) {
  final t = d.isNegative ? Duration.zero : d;
  return '${_two(t.inHours)}:${_two(t.inMinutes % 60)}:${_two(t.inSeconds % 60)}';
}

/// হোমপেজের উপরের অংশ: ছবির পটভূমি, বর্তমান নামাজ, পরবর্তী নামাজ ও পাঁচ ওয়াক্তের সারি।
/// ছবি: assets/images/home_light.jpg (লাইট মোড) ও home_dark.jpg (ডার্ক মোড)।
class HomeHero extends StatefulWidget {
  final VoidCallback onMenu;
  final VoidCallback onBell;
  const HomeHero({super.key, required this.onMenu, required this.onBell});

  @override
  State<HomeHero> createState() => _HomeHeroState();
}

class _HomeHeroState extends State<HomeHero> {
  Timer? _timer;
  DateTime _now = DateTime.now();
  PrayerTimeline? _tl;
  DateTime? _tlDay;
  UserLocation? _tlLoc;

  @override
  void initState() {
    super.initState();
    _timer = Timer.periodic(const Duration(seconds: 1), (_) {
      if (mounted) setState(() => _now = DateTime.now());
    });
  }

  @override
  void dispose() {
    _timer?.cancel();
    super.dispose();
  }

  PrayerTimeline? _timeline(UserLocation loc) {
    final day = DateTime(_now.year, _now.month, _now.day);
    if (_tl == null || _tlDay != day || !identical(_tlLoc, loc)) {
      _tl = PrayerTimeline.build(_now, loc.lat, loc.lon);
      _tlDay = day;
      _tlLoc = loc;
    }
    return _tl;
  }

  Widget _roundButton(IconData icon, String tooltip, VoidCallback onTap) {
    return IconButton(
      tooltip: tooltip,
      onPressed: onTap,
      icon: Icon(icon, color: Colors.white),
      style: IconButton.styleFrom(backgroundColor: Colors.black.withOpacity(0.32)),
    );
  }

  Widget _topBar(UserLocation loc) {
    return Row(
      children: [
        _roundButton(Icons.menu_rounded, 'সকল সেবা', widget.onMenu),
        Expanded(
          child: Column(
            children: [
              const Text(
                AppConstants.appName,
                style: TextStyle(color: Colors.white, fontSize: 26, fontWeight: FontWeight.bold, height: 1.1),
              ),
              const Text(
                'নামাজের সময়সূচি',
                style: TextStyle(color: Colors.white, fontSize: 13.5),
              ),
              const SizedBox(height: 4),
              Row(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  const Icon(Icons.location_on_rounded, color: AppColors.gold, size: 16),
                  const SizedBox(width: 3),
                  Flexible(
                    child: Text(
                      loc.fromGps ? 'আপনার বর্তমান অবস্থান' : 'ঢাকা, বাংলাদেশ',
                      overflow: TextOverflow.ellipsis,
                      style: const TextStyle(color: Colors.white, fontSize: 13),
                    ),
                  ),
                ],
              ),
            ],
          ),
        ),
        _roundButton(Icons.notifications_none_rounded, 'নামাজ রিমাইন্ডার', widget.onBell),
      ],
    );
  }

  Widget _currentCard(bool dark, Waqt? cur) {
    final fard = cur?.isFard ?? false;
    final name = cur?.name ?? '—';
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.symmetric(vertical: 14, horizontal: 16),
      decoration: BoxDecoration(
        color: (dark ? Colors.black : AppColors.darkGreen).withOpacity(0.64),
        borderRadius: BorderRadius.circular(26),
        border: Border.all(color: AppColors.gold, width: 1.4),
        boxShadow: [
          BoxShadow(color: AppColors.gold.withOpacity(0.25), blurRadius: 16, spreadRadius: 1),
        ],
      ),
      child: Column(
        children: [
          Text(
            fard ? 'বর্তমান নামাজ' : 'এখনকার সময়',
            style: const TextStyle(color: Colors.white, fontSize: 15),
          ),
          FittedBox(
            fit: BoxFit.scaleDown,
            child: Text(
              name,
              style: TextStyle(
                color: dark ? AppColors.gold : Colors.white,
                fontSize: 40,
                fontWeight: FontWeight.bold,
                height: 1.2,
              ),
            ),
          ),
          if (cur != null && fard) ...[
            Row(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                const Icon(Icons.schedule_rounded, color: AppColors.gold, size: 22),
                const SizedBox(width: 6),
                Text(
                  _hm(cur.start),
                  style: const TextStyle(color: AppColors.gold, fontSize: 24, fontWeight: FontWeight.bold),
                ),
              ],
            ),
            const SizedBox(height: 2),
            Text(
              'ওয়াক্ত শেষ হতে বাকি: ${_dur(cur.end.difference(_now))}',
              style: const TextStyle(color: Colors.white70, fontSize: 12.5),
            ),
          ] else if (cur != null)
            const Text(
              'এখন কোনো ফরজ নামাজের ওয়াক্ত নেই',
              style: TextStyle(color: Colors.white70, fontSize: 12.5),
            ),
        ],
      ),
    );
  }

  Widget _nextPill(Waqt? next) {
    if (next == null) return const SizedBox.shrink();
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.symmetric(vertical: 9, horizontal: 14),
      decoration: BoxDecoration(
        color: Colors.black.withOpacity(0.36),
        borderRadius: BorderRadius.circular(30),
        border: Border.all(color: Colors.white.withOpacity(0.25)),
      ),
      child: FittedBox(
        fit: BoxFit.scaleDown,
        child: Row(
          mainAxisSize: MainAxisSize.min,
          children: [
            Text(
              'পরবর্তী নামাজ: ${next.name}',
              style: const TextStyle(color: Colors.white, fontSize: 15.5, fontWeight: FontWeight.bold),
            ),
            const SizedBox(width: 8),
            const Icon(Icons.schedule_rounded, color: AppColors.gold, size: 18),
            const SizedBox(width: 4),
            Text(
              _hm(next.start),
              style: const TextStyle(color: AppColors.gold, fontSize: 16, fontWeight: FontWeight.bold),
            ),
          ],
        ),
      ),
    );
  }

  Widget _chips(PrayerTimeline? tl, Waqt? cur) {
    if (tl == null) return const SizedBox.shrink();
    final d = tl.today;
    final items = <MapEntry<String, DateTime>>[
      MapEntry('ফজর', d.fajr),
      MapEntry('যোহর', d.dhuhr),
      MapEntry('আসর', d.asr),
      MapEntry('মাগরিব', d.sunset),
      MapEntry('এশা', d.isha),
    ];
    return Row(
      children: [
        for (var i = 0; i < items.length; i++) ...[
          if (i > 0) const SizedBox(width: 6),
          Expanded(child: _chip(items[i].key, items[i].value, cur != null && cur.isFard && cur.name == items[i].key)),
        ],
      ],
    );
  }

  Widget _chip(String name, DateTime time, bool active) {
    return Container(
      padding: const EdgeInsets.symmetric(vertical: 8, horizontal: 2),
      decoration: BoxDecoration(
        color: active ? AppColors.gold : Colors.black.withOpacity(0.4),
        borderRadius: BorderRadius.circular(14),
        border: Border.all(color: active ? AppColors.gold : Colors.white.withOpacity(0.22)),
      ),
      child: FittedBox(
        fit: BoxFit.scaleDown,
        child: Column(
          children: [
            Text(
              name,
              style: TextStyle(
                color: active ? const Color(0xFF2B2200) : Colors.white,
                fontSize: 12.5,
                fontWeight: FontWeight.w600,
              ),
            ),
            Text(
              _hm(time),
              style: TextStyle(
                color: active ? const Color(0xFF2B2200) : Colors.white,
                fontSize: 14,
                fontWeight: FontWeight.bold,
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _background(bool dark) {
    return Image.asset(
      dark ? 'assets/images/home_dark.jpg' : 'assets/images/home_light.jpg',
      fit: BoxFit.cover,
      alignment: Alignment.topCenter,
      filterQuality: FilterQuality.high,
      errorBuilder: (context, error, stack) => Container(
        decoration: const BoxDecoration(
          gradient: LinearGradient(
            begin: Alignment.topCenter,
            end: Alignment.bottomCenter,
            colors: [AppColors.darkGreen, AppColors.primaryGreen],
          ),
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final dark = isDarkTheme(context);
    final topPad = MediaQuery.of(context).padding.top;

    return ValueListenableBuilder<UserLocation>(
      valueListenable: LocationService.current,
      builder: (context, loc, _) {
        final tl = _timeline(loc);
        final cur = tl?.currentWaqt(_now);
        final next = tl?.nextFardWaqt(_now);
        final bottomTint = dark ? const Color(0xFF07251A) : AppColors.darkGreen;

        return ClipRRect(
          borderRadius: const BorderRadius.only(
            bottomLeft: Radius.circular(32),
            bottomRight: Radius.circular(32),
          ),
          child: Stack(
            children: [
              Positioned.fill(child: _background(dark)),
              Positioned.fill(
                child: DecoratedBox(
                  decoration: BoxDecoration(
                    gradient: LinearGradient(
                      begin: Alignment.topCenter,
                      end: Alignment.bottomCenter,
                      colors: [
                        Colors.black.withOpacity(0.38),
                        Colors.transparent,
                        bottomTint.withOpacity(0.9),
                      ],
                      stops: const [0.0, 0.42, 1.0],
                    ),
                  ),
                ),
              ),
              Padding(
                padding: EdgeInsets.fromLTRB(16, topPad + 8, 16, 18),
                child: Column(
                  children: [
                    _topBar(loc),
                    const SizedBox(height: 16),
                    _currentCard(dark, cur),
                    const SizedBox(height: 10),
                    _nextPill(next),
                    const SizedBox(height: 10),
                    _chips(tl, cur),
                    const SizedBox(height: 6),
                    const Text(
                      'সময় আপনার অবস্থান থেকে হিসাব করা (আনুমানিক)',
                      style: TextStyle(color: Colors.white70, fontSize: 10.5),
                    ),
                  ],
                ),
              ),
            ],
          ),
        );
      },
    );
  }
}
