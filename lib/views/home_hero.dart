import 'dart:async';

import 'package:flutter/material.dart';

import '../core/app_colors.dart';
import '../core/app_settings.dart';
import '../core/app_theme.dart';
import '../core/constants.dart';
import '../core/hijri.dart';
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

const List<Shadow> _textShadow = [Shadow(color: Colors.black54, blurRadius: 6)];

/// হেডারের নিচের একটি বাটন (কুরআন, নামাজ, কিবলা, সেটিংস)।
class HomeHeroAction {
  final String label;
  final String subtitle;
  final IconData icon;
  final VoidCallback onTap;
  const HomeHeroAction(this.label, this.subtitle, this.icon, this.onTap);
}

/// হোমপেজের উপরের অংশ: ছবির পটভূমি, ডানে বর্তমান নামাজের কার্ড, পরবর্তী নামাজ,
/// পাঁচ ওয়াক্তের সারি এবং নিচে চারটি বাটন।
/// ছবি: assets/images/home_light.jpg (লাইট মোড) ও home_dark.jpg (ডার্ক মোড)।
class HomeHero extends StatefulWidget {
  final VoidCallback onMenu;
  final VoidCallback onBell;
  final List<HomeHeroAction> actions;
  const HomeHero({super.key, required this.onMenu, required this.onBell, this.actions = const []});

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

  // ---------- উপরের সারি ----------

  Widget _roundButton(IconData icon, String tooltip, VoidCallback onTap) {
    return IconButton(
      tooltip: tooltip,
      onPressed: onTap,
      icon: Icon(icon, color: Colors.white),
      style: IconButton.styleFrom(backgroundColor: Colors.black.withOpacity(0.32)),
    );
  }

  /// "শনিবার, ১২ ডিসেম্বর • ২১ জমাদিউস সানি ১৪৪৮"
  String _dateLine() {
    final h = Hijri.fromGregorian(_now, adjust: AppSettings.hijriAdjust.value);
    return '${kWeekdaysBn[_now.weekday - 1]}, ${bn(_now.day)} ${kGregorianMonthsBn[_now.month - 1]}'
        ' • ${bn(h.day)} ${Hijri.monthName(h.month)} ${bn(h.year)}';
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
                style: TextStyle(
                  color: Colors.white,
                  fontSize: 26,
                  fontWeight: FontWeight.bold,
                  height: 1.1,
                  shadows: _textShadow,
                ),
              ),
              const Text(
                'নামাজের সময়সূচি',
                style: TextStyle(color: Colors.white, fontSize: 13.5, shadows: _textShadow),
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
                      style: const TextStyle(color: Colors.white, fontSize: 13, shadows: _textShadow),
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 2),
              Container(
                padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 3),
                decoration: BoxDecoration(
                  color: Colors.black.withOpacity(0.42),
                  borderRadius: BorderRadius.circular(14),
                ),
                child: FittedBox(
                  fit: BoxFit.scaleDown,
                  child: Text(
                    _dateLine(),
                    style: const TextStyle(color: AppColors.gold, fontSize: 12, fontWeight: FontWeight.w600),
                  ),
                ),
              ),
            ],
          ),
        ),
        _roundButton(Icons.notifications_none_rounded, 'নামাজ রিমাইন্ডার', widget.onBell),
      ],
    );
  }

  // ---------- বর্তমান নামাজের কার্ড (ডানে) ----------

  Widget _currentCard(bool dark, Waqt? cur) {
    final fard = cur?.isFard ?? false;
    final name = cur?.name ?? '—';
    final labelColor = dark ? Colors.white : Colors.black87;
    final nameColor = dark ? AppColors.gold : AppColors.primaryGreen;
    final timeColor = dark ? Colors.white : AppColors.primaryGreen;
    final subColor = dark ? Colors.white70 : Colors.black54;

    return Container(
      padding: const EdgeInsets.symmetric(vertical: 12, horizontal: 10),
      decoration: BoxDecoration(
        color: dark ? Colors.black.withOpacity(0.58) : Colors.white.withOpacity(0.90),
        borderRadius: BorderRadius.circular(26),
        border: Border.all(
          color: dark ? AppColors.gold : Colors.white,
          width: dark ? 1.4 : 1.0,
        ),
        boxShadow: [
          BoxShadow(
            color: dark ? AppColors.gold.withOpacity(0.28) : Colors.black.withOpacity(0.14),
            blurRadius: 16,
            spreadRadius: dark ? 1 : 0,
            offset: dark ? Offset.zero : const Offset(0, 6),
          ),
        ],
      ),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          Text(
            fard ? 'বর্তমান নামাজ' : 'এখনকার সময়',
            style: TextStyle(color: labelColor, fontSize: 14.5, fontWeight: FontWeight.w600),
          ),
          FittedBox(
            fit: BoxFit.scaleDown,
            child: Text(
              name,
              style: TextStyle(color: nameColor, fontSize: 36, fontWeight: FontWeight.bold, height: 1.2),
            ),
          ),
          if (cur != null && fard) ...[
            Row(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                Icon(Icons.schedule_rounded, color: timeColor, size: 20),
                const SizedBox(width: 5),
                Text(
                  _hm(cur.start),
                  style: TextStyle(color: timeColor, fontSize: 22, fontWeight: FontWeight.bold),
                ),
              ],
            ),
            const SizedBox(height: 2),
            FittedBox(
              fit: BoxFit.scaleDown,
              child: Text(
                'শেষ হতে বাকি: ${_dur(cur.end.difference(_now))}',
                style: TextStyle(color: subColor, fontSize: 11.5),
              ),
            ),
          ] else if (cur != null)
            Text(
              'এখন কোনো ফরজ নামাজের ওয়াক্ত নেই',
              textAlign: TextAlign.center,
              style: TextStyle(color: subColor, fontSize: 11.5),
            ),
        ],
      ),
    );
  }

  // ---------- পরবর্তী নামাজ ও পাঁচ ওয়াক্ত ----------

  Widget _nextPill(bool dark, Waqt? next) {
    if (next == null) return const SizedBox.shrink();
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.symmetric(vertical: 9, horizontal: 14),
      decoration: BoxDecoration(
        color: dark ? Colors.black.withOpacity(0.55) : Colors.white.withOpacity(0.88),
        borderRadius: BorderRadius.circular(30),
        border: Border.all(
          color: dark ? AppColors.gold.withOpacity(0.7) : AppColors.primaryGreen.withOpacity(0.35),
        ),
      ),
      child: FittedBox(
        fit: BoxFit.scaleDown,
        child: Row(
          mainAxisSize: MainAxisSize.min,
          children: [
            Text(
              'পরবর্তী নামাজ: ${next.name}',
              style: TextStyle(
                color: dark ? Colors.white : Colors.black87,
                fontSize: 15.5,
                fontWeight: FontWeight.bold,
              ),
            ),
            const SizedBox(width: 8),
            Icon(Icons.schedule_rounded, color: dark ? AppColors.gold : AppColors.primaryGreen, size: 18),
            const SizedBox(width: 4),
            Text(
              _hm(next.start),
              style: TextStyle(
                color: dark ? AppColors.gold : AppColors.primaryGreen,
                fontSize: 16,
                fontWeight: FontWeight.bold,
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _chips(bool dark, PrayerTimeline? tl, Waqt? cur) {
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
          Expanded(
            child: _chip(
              dark,
              items[i].key,
              items[i].value,
              cur != null && cur.isFard && cur.name == items[i].key,
            ),
          ),
        ],
      ],
    );
  }

  Widget _chip(bool dark, String name, DateTime time, bool active) {
    final Color fill;
    final Color border;
    final Color text;
    if (dark) {
      fill = active ? AppColors.gold : Colors.black.withOpacity(0.5);
      border = active ? AppColors.gold : Colors.white.withOpacity(0.25);
      text = active ? const Color(0xFF2B2200) : Colors.white;
    } else {
      fill = active ? AppColors.primaryGreen : Colors.white.withOpacity(0.92);
      border = active ? AppColors.primaryGreen : Colors.black12;
      text = active ? Colors.white : Colors.black87;
    }
    return Container(
      padding: const EdgeInsets.symmetric(vertical: 8, horizontal: 2),
      decoration: BoxDecoration(
        color: fill,
        borderRadius: BorderRadius.circular(14),
        border: Border.all(color: border),
      ),
      child: FittedBox(
        fit: BoxFit.scaleDown,
        child: Column(
          children: [
            Text(name, style: TextStyle(color: text, fontSize: 12.5, fontWeight: FontWeight.w600)),
            Text(_hm(time), style: TextStyle(color: text, fontSize: 14, fontWeight: FontWeight.bold)),
          ],
        ),
      ),
    );
  }

  // ---------- চারটি বাটন ----------

  /// লাইট মোড: রঙিন গ্রেডিয়েন্টের বড় বাটন, প্রতি সারিতে দুটি।
  static const List<List<Color>> _lightPalettes = [
    [Color(0xFF34A853), Color(0xFF1B7A3A)],
    [Color(0xFF3B82F6), Color(0xFF1D4FBF)],
    [Color(0xFFFFB74D), Color(0xFFF08A1C)],
    [Color(0xFFB39DDB), Color(0xFF8566D1)],
  ];

  Widget _lightActions() {
    final items = widget.actions;
    final rows = <Widget>[];
    for (var i = 0; i < items.length; i += 2) {
      rows.add(
        Padding(
          padding: const EdgeInsets.only(bottom: 10),
          child: IntrinsicHeight(
            child: Row(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                Expanded(child: _lightTile(items[i], _lightPalettes[i % 4])),
                const SizedBox(width: 10),
                Expanded(
                  child: i + 1 < items.length
                      ? _lightTile(items[i + 1], _lightPalettes[(i + 1) % 4])
                      : const SizedBox(),
                ),
              ],
            ),
          ),
        ),
      );
    }
    return Column(children: rows);
  }

  Widget _lightTile(HomeHeroAction a, List<Color> colors) {
    return InkWell(
      onTap: a.onTap,
      borderRadius: BorderRadius.circular(22),
      child: Ink(
        decoration: BoxDecoration(
          borderRadius: BorderRadius.circular(22),
          gradient: LinearGradient(
            begin: Alignment.topLeft,
            end: Alignment.bottomRight,
            colors: colors,
          ),
          boxShadow: [
            BoxShadow(color: colors.last.withOpacity(0.35), blurRadius: 12, offset: const Offset(0, 6)),
          ],
        ),
        child: Padding(
          padding: const EdgeInsets.symmetric(vertical: 14, horizontal: 8),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              Icon(a.icon, color: Colors.white, size: 30),
              const SizedBox(height: 4),
              Text(
                a.label,
                textAlign: TextAlign.center,
                style: const TextStyle(color: Colors.white, fontSize: 16.5, fontWeight: FontWeight.bold),
              ),
              Text(
                a.subtitle,
                textAlign: TextAlign.center,
                style: const TextStyle(color: Colors.white, fontSize: 11),
              ),
            ],
          ),
        ),
      ),
    );
  }

  /// ডার্ক মোড: সোনালি রেখার গোল বাটন, এক সারিতে চারটি।
  static const List<Color> _darkIconColors = [
    Color(0xFF69F0AE),
    Color(0xFF80D8FF),
    Color(0xFFD1A3FF),
    AppColors.gold,
  ];

  Widget _darkActions() {
    final items = widget.actions;
    return Row(
      children: [
        for (var i = 0; i < items.length; i++)
          Expanded(child: _darkTile(items[i], _darkIconColors[i % 4])),
      ],
    );
  }

  Widget _darkTile(HomeHeroAction a, Color iconColor) {
    return InkWell(
      onTap: a.onTap,
      borderRadius: BorderRadius.circular(40),
      child: Padding(
        padding: const EdgeInsets.symmetric(vertical: 4),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Container(
              width: 64,
              height: 64,
              decoration: BoxDecoration(
                shape: BoxShape.circle,
                color: Colors.black.withOpacity(0.45),
                border: Border.all(color: AppColors.gold, width: 1.4),
                boxShadow: [
                  BoxShadow(color: AppColors.gold.withOpacity(0.22), blurRadius: 12),
                ],
              ),
              child: Icon(a.icon, color: iconColor, size: 30),
            ),
            const SizedBox(height: 6),
            FittedBox(
              fit: BoxFit.scaleDown,
              child: Text(
                a.label,
                style: const TextStyle(color: Colors.white, fontSize: 13, fontWeight: FontWeight.bold),
              ),
            ),
          ],
        ),
      ),
    );
  }

  // ---------- পটভূমি ও পুরো দৃশ্য ----------

  Widget _background(bool dark) {
    return Image.asset(
      dark ? 'assets/images/home_dark.jpg' : 'assets/images/home_light.jpg',
      fit: BoxFit.cover,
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

  Widget _scene(bool dark, double topPad, UserLocation loc, PrayerTimeline? tl, Waqt? cur, Waqt? next) {
    final pageBg = dark ? AppColors.darkBg : AppColors.background;
    return LayoutBuilder(
      builder: (context, box) {
        final w = box.maxWidth;
        final imgSize = w * 1.28;
        return ClipRect(
          child: Stack(
            children: [
              // ছবি বামে সরিয়ে বসানো, যাতে মসজিদ বামে থাকে আর ডানে কার্ডের জায়গা হয়
              Positioned.fill(
                child: Stack(
                  clipBehavior: Clip.hardEdge,
                  children: [
                    Positioned(
                      // ডার্কে চাঁদ বামে সরে যায় (অ্যাপের নামের সঙ্গে জট এড়াতে), গম্বুজও কার্ড থেকে মুক্ত থাকে
                      left: -w * (dark ? 0.34 : 0.26),
                      top: 0,
                      width: imgSize,
                      height: imgSize,
                      child: _background(dark),
                    ),
                  ],
                ),
              ),
              // ওপরে হালকা ছায়া (লেখা পড়ার জন্য), নিচে পাতার রঙে মিলিয়ে যাওয়া
              Positioned.fill(
                child: DecoratedBox(
                  decoration: BoxDecoration(
                    gradient: LinearGradient(
                      begin: Alignment.topCenter,
                      end: Alignment.bottomCenter,
                      colors: [
                        Colors.black.withOpacity(0.40),
                        Colors.transparent,
                        pageBg.withOpacity(0.0),
                        pageBg,
                      ],
                      stops: const [0.0, 0.22, 0.56, 0.88],
                    ),
                  ),
                ),
              ),
              Padding(
                padding: EdgeInsets.fromLTRB(16, topPad + 8, 16, 10),
                child: Column(
                  children: [
                    _topBar(loc),
                    const SizedBox(height: 14),
                    Row(
                      children: [
                        const Spacer(flex: 10),
                        Expanded(flex: 11, child: _currentCard(dark, cur)),
                      ],
                    ),
                    const SizedBox(height: 12),
                    _nextPill(dark, next),
                    const SizedBox(height: 10),
                    _chips(dark, tl, cur),
                    const SizedBox(height: 6),
                    Text(
                      'সময় আপনার অবস্থান থেকে হিসাব করা (আনুমানিক)',
                      style: TextStyle(color: dark ? Colors.white70 : AppColors.subtle, fontSize: 10.5),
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
        return Column(
          children: [
            _scene(dark, topPad, loc, tl, cur, next),
            if (widget.actions.isNotEmpty)
              Padding(
                padding: const EdgeInsets.fromLTRB(16, 4, 16, 0),
                child: dark ? _darkActions() : _lightActions(),
              ),
          ],
        );
      },
    );
  }
}
