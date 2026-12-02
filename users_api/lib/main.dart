import 'dart:async';

import 'package:flutter/widgets.dart';
import 'package:provider/provider.dart';
import 'package:shared_preferences/shared_preferences.dart';

import 'core/env.dart';

import 'app.dart';
import 'core/api/api_client.dart';
import 'core/storage/secure_store.dart';
import 'features/auth/auth_model.dart';
import 'features/settings/settings_model.dart';
import 'features/users/fake_user_repository.dart';
import 'features/users/user_repository.dart';
import 'features/users/users_cache.dart';
import 'features/users/users_model.dart';

import 'package:flutter/foundation.dart';

Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized(); // 1. binding
  final prefs = SharedPreferencesAsync();
  final dark = await prefs.getBool('darkMode') ?? false; // 2. диск
  final city = await prefs.getString('cityFilter');
  const store = SecureStore();
  final token = await store.readToken();
  // developer override: only debug builds read it
  final devHost = kDebugMode ? await prefs.getString('devHost') : null;

  // composition root: the only place that chooses an implementation
  final UserRepository repo = Env.useFakes
      ? FakeUserRepository()
      : HttpUserRepository(
          ApiClient(store, host: devHost ?? Env.host),
          UsersCache(),
        );

  runApp(
    // 3. только теперь первый кадр
    MultiProvider(
      providers: [
        ChangeNotifierProvider(create: (_) => AuthModel(store, token)),
        ChangeNotifierProvider(
          create: (_) => SettingsModel(prefs, dark: dark, city: city),
        ),
        ChangeNotifierProvider(
          create: (_) {
            final model = UsersModel(repo);
            unawaited(model.load());
            return model;
          },
        ),
      ],
      child: const App(),
    ),
  );
}
