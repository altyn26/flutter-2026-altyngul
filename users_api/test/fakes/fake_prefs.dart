import 'package:shared_preferences/shared_preferences.dart';

/// No disk. Any call fails loudly — the screen test only reads `city`.
class FakePrefs implements SharedPreferencesAsync {
  @override
  dynamic noSuchMethod(Invocation invocation) => super.noSuchMethod(invocation);
}
