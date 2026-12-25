import 'package:flutter_test/flutter_test.dart';
import 'package:savestate/models/wrapped_demo.dart';
import 'package:savestate/models/wrapped_derived.dart';

WrappedData _sample({
  int hours = 100,
  int gamesPlayed = 3,
  int? newGamesTried = 2,
  int? sessions = 20,
  WrappedTrophiesData? trophies,
  List<WrappedHallEntry> hallOfFame = const [],
}) {
  return WrappedData(
    schema: 1,
    year: 2026,
    profile: const WrappedProfile(
      name: 'Player',
      joinedYear: 2024,
      avatarAsset: '/avatars/avatar_14.png',
    ),
    totals: WrappedTotals(
      hours: hours,
      gamesPlayed: gamesPlayed,
      newGamesTried: newGamesTried,
      avgHoursPerActiveDay: 2.5,
    ),
    topGames: [
      WrappedTopGame(
        rank: 1,
        title: 'Game One',
        hours: 60,
        pctOfTotal: 60,
        sessions: sessions,
        coverUrl: null,
        trophies: null,
      ),
      const WrappedTopGame(
        rank: 2,
        title: 'Game Two',
        hours: 40,
        pctOfTotal: 40,
        sessions: null,
        coverUrl: null,
        trophies: null,
      ),
    ],
    mosaicGames: const [
      WrappedMosaicGame(title: 'Game One', coverUrl: null),
      WrappedMosaicGame(title: 'game one', coverUrl: null),
      WrappedMosaicGame(title: 'Game Two', coverUrl: null),
      WrappedMosaicGame(title: 'Game Three', coverUrl: null),
    ],
    genres: const [WrappedGenre(name: 'RPG', pct: 100)],
    rhythm: const WrappedRhythm(
      daysPlayed: 40,
      longestStreak: 14,
      weekdayHours: [10, 12, 8, 9, 20, 25, 16],
      biggestDay: WrappedBiggestDay(
        date: '2026-04-05',
        hours: 9,
        game: 'Game One',
      ),
      mostReturnedGame: WrappedMostReturned(title: 'Game One', daysPlayed: 22),
    ),
    months: const [
      WrappedMonthSummary(
        month: 4,
        hours: 100,
        gamesPlayed: 3,
        topGame: WrappedMonthTopGame(title: 'Game One', hours: 60, coverUrl: null),
        trophies: null,
      ),
    ],
    hallOfFame: hallOfFame,
    trophies: trophies,
    yearTheme: const WrappedYearTheme(glitchPattern: 1, accentOrder: [0, 1, 2]),
  );
}

void main() {
  test('gates trophy slides strictly on per-user earn dates and hall of fame', () {
    final without = _sample();
    final idsWithout = visibleSlideIds(without);
    expect(idsWithout, isNot(contains(WrappedSlideId.trophiesHappened)));
    expect(idsWithout, isNot(contains(WrappedSlideId.youEarnedThem)));
    expect(idsWithout, isNot(contains(WrappedSlideId.rememberMoments)));
    expect(idsWithout, isNot(contains(WrappedSlideId.hallOfFame)));

    final undated = _sample(
      trophies: const WrappedTrophiesData(
        available: true,
        hasEarnDates: false,
        total: 10,
        level: null,
        growthPct: null,
        platinum: 1,
        gold: 2,
        silver: 3,
        bronze: 4,
        highlights: [
          WrappedTrophyHighlight(
            game: 'Game One',
            coverUrl: null,
            tier: 'platinum',
            title: 'Master',
            desc: 'Earned all trophies',
          ),
        ],
        biggestHaulGame: 'Game One',
      ),
    );
    expect(undated.hasTrophies, isFalse);
    expect(visibleSlideIds(undated), isNot(contains(WrappedSlideId.trophiesHappened)));
    expect(visibleSlideIds(undated), isNot(contains(WrappedSlideId.youEarnedThem)));
    expect(visibleSlideIds(undated), isNot(contains(WrappedSlideId.rememberMoments)));

    final withAll = _sample(
      hallOfFame: const [
        WrappedHallEntry(year: 2025, title: 'A', coverUrl: null),
        WrappedHallEntry(year: 2024, title: 'B', coverUrl: null),
      ],
      trophies: const WrappedTrophiesData(
        available: true,
        hasEarnDates: true,
        total: 10,
        level: null,
        growthPct: null,
        platinum: 1,
        gold: 2,
        silver: 3,
        bronze: 4,
        highlights: [
          WrappedTrophyHighlight(
            game: 'Game One',
            coverUrl: null,
            tier: 'platinum',
            title: 'Master',
            desc: 'Earned all trophies',
          ),
        ],
        biggestHaulGame: 'Game One',
      ),
    );
    final idsWith = visibleSlideIds(withAll);
    expect(idsWith, contains(WrappedSlideId.trophiesHappened));
    expect(idsWith, contains(WrappedSlideId.youEarnedThem));
    expect(idsWith, contains(WrappedSlideId.rememberMoments));
    expect(idsWith, contains(WrappedSlideId.hallOfFame));
  });

  test('deduplicates lookingBackMosaic and validates contract errors', () {
    final valid = _sample(newGamesTried: null, sessions: null);
    expect(lookingBackMosaic(valid).map((g) => g.title), [
      'Game One',
      'Game Two',
      'Game Three',
    ]);
    expect(findWrappedContractErrors(valid), isEmpty);

    final bad = _sample(hours: 90, gamesPlayed: 2, newGamesTried: 5);
    expect(findWrappedContractErrors(bad).length, 3);
  });

  test('formats weekday, month, day, share pct, and streak helpers', () {
    expect(computeSharePct(0, 100), 0);
    expect(computeSharePct(1, 500), 1);
    expect(streakLabel(14), 'Locked\u2011in 14\u2011day streak');
    expect(busiestWeekday([10, 12, 8, 9, 20, 25, 16]).shortLabel, 'Sat');
    expect(busiestMonth(_sample().months)?.name, 'April');
    expect(formatWrappedDay('2026-04-05'), '5 Apr');
  });
}
