import 'wrapped_demo.dart';

enum WrappedSlideId {
  cover,
  lookingBack,
  mostPlayed,
  topDetails,
  hallOfFame,
  topGenres,
  yearHappened,
  howItPlayedOut,
  monthlyBreakdown,
  yourRhythm,
  trophiesHappened,
  youEarnedThem,
  rememberMoments,
  thankYou,
}

const weekdayShortLabels = ['Mon', 'Tue', 'Wed', 'Thu', 'Fri', 'Sat', 'Sun'];
const weekdayFullLabels = [
  'Monday',
  'Tuesday',
  'Wednesday',
  'Thursday',
  'Friday',
  'Saturday',
  'Sunday',
];

const monthFullNames = [
  'January',
  'February',
  'March',
  'April',
  'May',
  'June',
  'July',
  'August',
  'September',
  'October',
  'November',
  'December',
];

const monthShortNames = [
  'JAN',
  'FEB',
  'MAR',
  'APR',
  'MAY',
  'JUN',
  'JUL',
  'AUG',
  'SEP',
  'OCT',
  'NOV',
  'DEC',
];

String monthFullName(int monthNumber) {
  final idx = (monthNumber - 1).clamp(0, 11);
  return monthFullNames[idx];
}

String monthShortName(int monthNumber) {
  final idx = (monthNumber - 1).clamp(0, 11);
  return monthShortNames[idx];
}

List<WrappedSlideId> visibleSlideIds(WrappedData data) {
  final slides = <WrappedSlideId>[
    WrappedSlideId.cover,
    WrappedSlideId.lookingBack,
    WrappedSlideId.mostPlayed,
    WrappedSlideId.topDetails,
  ];
  if (data.hallOfFame.length >= 2) {
    slides.add(WrappedSlideId.hallOfFame);
  }
  slides.addAll([
    WrappedSlideId.topGenres,
    WrappedSlideId.yearHappened,
    WrappedSlideId.howItPlayedOut,
    WrappedSlideId.monthlyBreakdown,
    WrappedSlideId.yourRhythm,
  ]);
  if (data.hasTrophies) {
    slides.addAll([
      WrappedSlideId.trophiesHappened,
      WrappedSlideId.youEarnedThem,
      if (data.trophies?.hasHighlights ?? false) WrappedSlideId.rememberMoments,
    ]);
  }
  slides.add(WrappedSlideId.thankYou);
  return slides;
}

int computeSharePct(int hours, int totalHours) {
  if (totalHours <= 0 || hours <= 0) return 0;
  final pct = ((hours / totalHours) * 100).round();
  return pct < 1 ? 1 : pct;
}

String streakLabel(int longestStreak) {
  if (longestStreak >= 30) return 'Unstoppable $longestStreak\u2011day streak';
  if (longestStreak >= 14) return 'Locked\u2011in $longestStreak\u2011day streak';
  if (longestStreak >= 7) return 'Steady $longestStreak\u2011day streak';
  if (longestStreak >= 2) return '$longestStreak\u2011day streak';
  return 'Every session counts';
}

({int index, String shortLabel, String fullLabel, int hours, int pct})
    busiestWeekday(List<int> weekdayHours) {
  var bestIdx = 0;
  var bestVal = -1;
  var sum = 0;
  for (var i = 0; i < 7; i++) {
    final val = i < weekdayHours.length ? weekdayHours[i] : 0;
    sum += val;
    if (val > bestVal) {
      bestVal = val;
      bestIdx = i;
    }
  }
  final safeHours = bestVal < 0 ? 0 : bestVal;
  return (
    index: bestIdx,
    shortLabel: weekdayShortLabels[bestIdx],
    fullLabel: weekdayFullLabels[bestIdx],
    hours: safeHours,
    pct: sum > 0 ? ((safeHours / sum) * 100).round() : 0,
  );
}

({int month, String name, int hours, String topGameTitle})? busiestMonth(
  List<WrappedMonthSummary> months,
) {
  if (months.isEmpty) return null;
  var best = months.first;
  for (final m in months) {
    if (m.hours > best.hours) best = m;
  }
  return (
    month: best.month,
    name: monthFullName(best.month),
    hours: best.hours,
    topGameTitle: best.topGame.title,
  );
}

String formatWrappedDay(String isoDate) {
  final match = RegExp(r'^(\d{4})-(\d{2})-(\d{2})$').firstMatch(isoDate.trim());
  if (match == null) return isoDate;
  final monthIdx = (int.parse(match.group(2)!) - 1).clamp(0, 11);
  final day = int.parse(match.group(3)!);
  final short = monthShortNames[monthIdx];
  return '$day ${short[0]}${short.substring(1).toLowerCase()}';
}

({double hue, bool circleMotif, String monogram}) titlePosterSpec(String title) {
  var h = 2166136261;
  for (var i = 0; i < title.length; i++) {
    h ^= title.codeUnitAt(i);
    h = (h * 16777619) & 0xFFFFFFFF;
  }
  final hue = (h % 360).toDouble();
  final circleMotif = ((h >> 4) & 1) == 0;
  final words = title
      .replaceAll(RegExp(r'[^A-Za-z0-9 ]+'), ' ')
      .trim()
      .split(RegExp(r'\s+'))
      .where((w) => w.isNotEmpty)
      .toList();
  final monogram = words.length >= 2
      ? '${words[0][0]}${words[1][0]}'.toUpperCase()
      : (words.isNotEmpty
              ? words[0].substring(0, words[0].length >= 2 ? 2 : 1)
              : 'SS')
          .toUpperCase();
  return (hue: hue, circleMotif: circleMotif, monogram: monogram);
}
