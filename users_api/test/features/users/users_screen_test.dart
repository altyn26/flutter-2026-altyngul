import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:provider/provider.dart';
import 'package:users_api/features/settings/settings_model.dart';
import 'package:users_api/features/users/users_model.dart';
import 'package:users_api/features/users/users_screen.dart';

import '../../fakes/fake_prefs.dart';
import '../../fakes/fake_user_repository.dart';

void main() {
  testWidgets('shows the offline view and Retry', (tester) async {
    // arrange: a model that already failed with NoConnection
    final model = UsersModel(
      FakeUserRepository(fail: true, delay: const Duration(milliseconds: 100)),
    );
    await tester.runAsync(model.load);

    await tester.pumpWidget(
      MaterialApp(
        home: MultiProvider(
          providers: [
            ChangeNotifierProvider<UsersModel>.value(value: model),
            ChangeNotifierProvider(
              create: (_) =>
                  SettingsModel(FakePrefs(), dark: false, city: null),
            ),
          ],
          child: const UsersScreen(),
        ),
      ),
    );

    // assert: the offline view
    expect(find.textContaining('No connection'), findsOneWidget);

    // act: Retry → loading
    await tester.tap(find.text('Retry'));
    await tester.pump();
    expect(find.byType(CircularProgressIndicator), findsOneWidget);

    // let the fake finish so no timer is left pending
    await tester.pump(const Duration(milliseconds: 200));
  });
}
