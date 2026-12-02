import 'package:users_api/features/users/user.dart';
import 'package:users_api/features/users/users_cache.dart';

/// No disk: the cache lives in a field.
class FakeUsersCache implements UsersCache {
  List<User>? saved;

  @override
  Future<void> save(List<User> users) async => saved = users;

  @override
  Future<List<User>?> load() async => saved;

  @override
  dynamic noSuchMethod(Invocation invocation) => super.noSuchMethod(invocation);
}
