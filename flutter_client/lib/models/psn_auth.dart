class PsnAuthStatus {
  final String state;
  final String? expiresAt;
  final double? daysLeft;
  final String? lastOkAt;
  final String? lastCheckedAt;
  final String? lastError;

  const PsnAuthStatus({
    required this.state,
    this.expiresAt,
    this.daysLeft,
    this.lastOkAt,
    this.lastCheckedAt,
    this.lastError,
  });

  static const unknown = PsnAuthStatus(state: 'unknown');

  bool get showsBanner =>
      state == 'warn4' || state == 'warn1' || state == 'expired';

  factory PsnAuthStatus.fromJson(Object? raw) {
    if (raw is! Map) return unknown;
    final map = Map<String, dynamic>.from(raw);
    final state = map['state']?.toString() ?? 'unknown';
    const known = {'unknown', 'ok', 'warn4', 'warn1', 'expired'};
    final days = map['daysLeft'];
    return PsnAuthStatus(
      state: known.contains(state) ? state : 'unknown',
      expiresAt: _text(map['expiresAt']),
      daysLeft: days is num ? days.toDouble() : null,
      lastOkAt: _text(map['lastOkAt']),
      lastCheckedAt: _text(map['lastCheckedAt']),
      lastError: _text(map['lastError']),
    );
  }
}

String? _text(Object? raw) {
  final value = raw?.toString().trim() ?? '';
  return value.isEmpty ? null : value;
}

String? psnBannerDismissKey(PsnAuthStatus status, DateTime localNow) {
  final expires = status.expiresAt ?? 'none';
  switch (status.state) {
    case 'warn4':
      return 'psnWarn|$expires|4d';
    case 'warn1':
      return 'psnWarn|$expires|1d';
    case 'expired':
      final y = localNow.year.toString().padLeft(4, '0');
      final m = localNow.month.toString().padLeft(2, '0');
      final d = localNow.day.toString().padLeft(2, '0');
      return 'psnExpired|$expires|$y-$m-$d';
    default:
      return null;
  }
}

String? psnBannerText(PsnAuthStatus status) {
  if (status.state == 'warn4' || status.state == 'warn1') {
    final days = status.daysLeft;
    if (days == null) {
      return 'PSN session expires soon. See README section 3 to renew.';
    }
    final n = days.ceil().clamp(1, 9999);
    final unit = n == 1 ? 'day' : 'days';
    return 'PSN session expires in $n $unit. See README section 3 to renew.';
  }
  if (status.state == 'expired') {
    return 'PSN session expired. Trophy catalog updates are paused. See README section 3 to renew, then run catalog sync from Sync Health.';
  }
  return null;
}
