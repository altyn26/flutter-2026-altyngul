import 'dart:io';

import 'package:flutter_test/flutter_test.dart';
import 'package:http/http.dart' as http;
import 'package:http/testing.dart';
import 'package:users_api/core/api/api_client.dart';
import 'package:users_api/core/api/api_exception.dart';
import 'package:users_api/features/users/user_repository.dart';

import '../../fakes/fake_secure_store.dart';
import '../../fakes/fake_users_cache.dart';

/// A real HttpUserRepository whose network is a MockClient.
HttpUserRepository repoWith(MockClientHandler handler) => HttpUserRepository(
  ApiClient(FakeSecureStore(), client: MockClient(handler)),
  FakeUsersCache(),
);

void main() {
  group('HttpUserRepository maps HTTP to exceptions', () {
    test('404 → NotFoundException', () async {
      final repo = repoWith(
        (_) async => http.Response('{"error":"gone"}', 404),
      );
      await expectLater(repo.getById(99), throwsA(isA<NotFoundException>()));
    });

    test('500 → ServerException', () async {
      final repo = repoWith((_) async => http.Response('oops', 500));
      await expectLater(repo.getById(1), throwsA(isA<ServerException>()));
    });

    test('SocketException → NoConnectionException', () async {
      final repo = repoWith((_) async => throw const SocketException('down'));
      await expectLater(repo.getById(1), throwsA(isA<NoConnectionException>()));
    });

    test('lat as a number → BadResponseException, not a crash', () async {
      const body = '''
[{"id": 1, "name": "Leanne Graham", "username": "Bret",
  "email": "Sincere@april.biz", "phone": "1", "website": null,
  "address": {"street": "s", "suite": "s", "city": "Gwenborough",
    "zipcode": "z", "geo": {"lat": -37.3159, "lng": "81.1496"}},
  "company": {"name": "c", "catchPhrase": "p"}}]
''';
      final repo = repoWith((_) async => http.Response(body, 200));
      await expectLater(repo.getAll(), throwsA(isA<BadResponseException>()));
    });
  });
}
