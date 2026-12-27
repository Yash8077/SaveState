import 'dart:async';
import 'dart:convert';

import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:http/http.dart' as http;
import 'package:http/testing.dart';
import 'package:savestate/services/api_client.dart';
import 'package:savestate/state/auth_controller.dart';
import 'package:shared_preferences/shared_preferences.dart';

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  test('corrupt secure storage clears token and still marks ready', () async {
    SharedPreferences.setMockInitialValues({
      'savestate.user_v1': jsonEncode({
        'id': 'u1',
        'email': 'a@b.com',
        'name': 'Alex',
      }),
    });
    var deleted = false;
    final api = ApiClient(
      client: MockClient((_) async => http.Response('null', 200)),
    );
    final auth = AuthController(
      api,
      readToken: (_) async =>
          throw PlatformException(code: 'decrypt', message: 'AEADBadTag'),
      deleteToken: (_) async {
        deleted = true;
      },
    );

    await auth.load();

    expect(auth.ready, isTrue);
    expect(auth.isSignedIn, isFalse);
    expect(api.sessionToken, isNull);
    expect(deleted, isTrue);
    final prefs = await SharedPreferences.getInstance();
    expect(prefs.getString('savestate.user_v1'), isNull);
  });

  test('hanging secure storage times out and marks ready', () async {
    SharedPreferences.setMockInitialValues({});
    final never = Completer<String?>();
    final api = ApiClient(
      client: MockClient((_) async => http.Response('null', 200)),
    );
    final auth = AuthController(
      api,
      readToken: (_) => never.future,
      deleteToken: (_) async {},
      storageTimeout: const Duration(milliseconds: 50),
    );

    await auth.load();

    expect(auth.ready, isTrue);
    expect(auth.isSignedIn, isFalse);
    expect(api.sessionToken, isNull);
  });

  test('valid token hydrates cached user and keeps it on transient error',
      () async {
    SharedPreferences.setMockInitialValues({
      'savestate.user_v1': jsonEncode({
        'id': 'u1',
        'email': 'a@b.com',
        'name': 'Alex',
      }),
    });
    final api = ApiClient(
      client: MockClient((_) async => http.Response('server error', 500)),
    );
    final auth = AuthController(
      api,
      readToken: (_) async => 'tok-123',
      deleteToken: (_) async {},
    );

    await auth.load();

    expect(auth.ready, isTrue);
    expect(auth.isSignedIn, isTrue);
    expect(auth.user?.name, 'Alex');
    expect(api.sessionToken, 'tok-123');
  });

  test('expired session response clears cached user and token', () async {
    SharedPreferences.setMockInitialValues({
      'savestate.user_v1': jsonEncode({
        'id': 'u1',
        'email': 'a@b.com',
        'name': 'Alex',
      }),
    });
    var deleted = false;
    final api = ApiClient(
      client: MockClient((_) async => http.Response('null', 200)),
    );
    final auth = AuthController(
      api,
      readToken: (_) async => 'tok-expired',
      deleteToken: (_) async {
        deleted = true;
      },
    );

    await auth.load();

    expect(auth.ready, isTrue);
    expect(auth.isSignedIn, isFalse);
    expect(api.sessionToken, isNull);
    expect(deleted, isTrue);
  });
}
