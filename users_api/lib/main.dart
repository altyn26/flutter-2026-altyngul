import 'dart:async';

import 'package:flutter/widgets.dart';
import 'package:provider/provider.dart';
import 'package:shared_preferences/shared_preferences.dart';

import 'app.dart';
import 'core/api/api_client.dart';
import 'core/storage/secure_store.dart';
import 'features/auth/auth_model.dart';
import 'features/settings/settings_model.dart';
import 'features/users/user_repository.dart';
import 'features/users/users_cache.dart';
import 'features/users/users_model.dart';

Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized(); // 1. binding
  final prefs = SharedPreferencesAsync();
  final dark = await prefs.getBool('darkMode') ?? false; // 2. диск
  final city = await prefs.getString('cityFilter');
  const store = SecureStore();
  final token = await store.readToken();

  runApp(
    // 3. только теперь первый кадр
    MultiProvider(
      providers: [
        ChangeNotifierProvider(create: (_) => AuthModel(store, token)),
        ChangeNotifierProvider(
          create: (_) => SettingsModel(prefs, dark: dark, city: city),
        ),
        ChangeNotifierProvider(
          // composition root: the only place that wires the dependencies
          create: (_) {
            final model = UsersModel(
              UserRepository(ApiClient(store), UsersCache()),
            );
            unawaited(model.load());
            return model;
          },
        ),
      ],
      child: const App(),
    ),
  );
}
