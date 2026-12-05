import 'dart:io';

import 'package:flutter/foundation.dart';
import 'package:flutter_local_notifications/flutter_local_notifications.dart';
import 'package:timezone/data/latest.dart' as tzdata;
import 'package:timezone/timezone.dart' as tz;

import '../models/psn_auth.dart';

const psnWarn4NotificationId = 7001;
const psnWarn1NotificationId = 7002;
const psnExpiredNotificationId = 7003;

final FlutterLocalNotificationsPlugin _plugin = FlutterLocalNotificationsPlugin();
bool _ready = false;

Future<void> syncPsnNotifications(PsnAuthStatus status) async {
  if (kIsWeb || !Platform.isAndroid) return;
  try {
    await _schedule(status);
  } catch (_) {
    /* A notification failure must not block the banner. */
  }
}

Future<void> _schedule(PsnAuthStatus status) async {
  await _ensureReady();
  await _plugin.cancel(psnWarn4NotificationId);
  await _plugin.cancel(psnWarn1NotificationId);
  await _plugin.cancel(psnExpiredNotificationId);

  final expires = DateTime.tryParse(status.expiresAt ?? '');
  if (expires == null) return;

  final slots = <int, DateTime>{
    psnWarn4NotificationId: expires.subtract(const Duration(days: 4)),
    psnWarn1NotificationId: expires.subtract(const Duration(days: 1)),
    psnExpiredNotificationId: expires,
  };
  final future = slots.entries.where((slot) => slot.value.isAfter(DateTime.now()));
  if (future.isEmpty) return;

  final android = _plugin.resolvePlatformSpecificImplementation<
      AndroidFlutterLocalNotificationsPlugin>();
  final enabled = await android?.areNotificationsEnabled();
  if (enabled != true) {
    await android?.requestNotificationsPermission();
  }

  const details = NotificationDetails(
    android: AndroidNotificationDetails(
      'psn_session',
      'PSN session',
      channelDescription: 'Warns before the PlayStation catalog session expires.',
      importance: Importance.defaultImportance,
      priority: Priority.defaultPriority,
    ),
  );

  for (final slot in future) {
    await _plugin.zonedSchedule(
      slot.key,
      'SaveState',
      _body(slot.key),
      tz.TZDateTime.from(slot.value.toUtc(), tz.UTC),
      details,
      androidScheduleMode: AndroidScheduleMode.inexactAllowWhileIdle,
    );
  }
}

String _body(int id) {
  if (id == psnExpiredNotificationId) {
    return psnBannerText(const PsnAuthStatus(state: 'expired'))!;
  }
  final days = id == psnWarn1NotificationId ? 1.0 : 4.0;
  final state = id == psnWarn1NotificationId ? 'warn1' : 'warn4';
  return psnBannerText(PsnAuthStatus(state: state, daysLeft: days))!;
}

Future<void> _ensureReady() async {
  if (_ready) return;
  tzdata.initializeTimeZones();
  await _plugin.initialize(
    const InitializationSettings(
      android: AndroidInitializationSettings('@mipmap/ic_launcher'),
    ),
  );
  _ready = true;
}
