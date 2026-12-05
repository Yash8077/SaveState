import 'package:flutter_test/flutter_test.dart';
import 'package:savestate/models/psn_auth.dart';

void main() {
  const expires = '2026-12-09T12:00:00.000Z';
  final local = DateTime(2026, 12, 5, 21, 0);

  test('missing payload stays unknown', () {
    expect(PsnAuthStatus.fromJson(null).state, 'unknown');
    expect(PsnAuthStatus.fromJson(null).showsBanner, isFalse);
  });

  test('warn4 and warn1 use different dismissal keys', () {
    final warn4 = PsnAuthStatus(state: 'warn4', expiresAt: expires, daysLeft: 4);
    final warn1 = PsnAuthStatus(state: 'warn1', expiresAt: expires, daysLeft: 1);
    expect(psnBannerDismissKey(warn4, local), 'psnWarn|$expires|4d');
    expect(psnBannerDismissKey(warn1, local), 'psnWarn|$expires|1d');
    expect(
      psnBannerDismissKey(warn4, local),
      isNot(psnBannerDismissKey(warn1, local)),
    );
  });

  test('expired dismissal is per local day and uses none without an expiry', () {
    final expired = PsnAuthStatus(state: 'expired', expiresAt: expires);
    final noDate = PsnAuthStatus(state: 'expired');
    expect(
      psnBannerDismissKey(expired, local),
      'psnExpired|$expires|2026-12-05',
    );
    expect(
      psnBannerDismissKey(expired, DateTime(2026, 12, 6)),
      'psnExpired|$expires|2026-12-06',
    );
    expect(psnBannerDismissKey(noDate, local), 'psnExpired|none|2026-12-05');
  });

  test('ok and unknown are not dismissible', () {
    expect(psnBannerDismissKey(PsnAuthStatus.unknown, local), isNull);
    expect(
      psnBannerDismissKey(const PsnAuthStatus(state: 'ok'), local),
      isNull,
    );
    expect(psnBannerText(const PsnAuthStatus(state: 'ok')), isNull);
  });

  test('banner text names the remaining days and the expired pause', () {
    expect(
      psnBannerText(const PsnAuthStatus(state: 'warn4', daysLeft: 4)),
      'PSN session expires in 4 days. See README section 3 to renew.',
    );
    expect(
      psnBannerText(const PsnAuthStatus(state: 'warn1', daysLeft: 0.2)),
      'PSN session expires in 1 day. See README section 3 to renew.',
    );
    expect(
      psnBannerText(const PsnAuthStatus(state: 'expired')),
      contains('Trophy catalog updates are paused'),
    );
  });
}
