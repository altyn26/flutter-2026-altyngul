import 'package:users_api/core/storage/secure_store.dart';

/// No disk: there is never a token.
class FakeSecureStore implements SecureStore {
  @override
  Future<String?> readToken() async => null;

  // any other method of SecureStore is not needed in these tests
  @override
  dynamic noSuchMethod(Invocation invocation) => super.noSuchMethod(invocation);
}
