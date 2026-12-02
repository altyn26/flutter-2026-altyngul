import '../settings/settings_model.dart';
import '../settings/settings_screen.dart';

import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../../core/api/api_exception.dart';
import 'widgets/access_error.dart';
import 'widgets/generic_error.dart';
import 'widgets/server_error.dart';
import 'user.dart';
import 'user_detail_screen.dart';
import 'users_model.dart';
import 'new_user_screen.dart';
import 'widgets/loading_view.dart';
import 'widgets/message_view.dart';
import 'widgets/offline.dart';
import 'widgets/user_list.dart';

class UsersScreen extends StatelessWidget {
  const UsersScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final m = context.watch<UsersModel>();
    final city = context.watch<SettingsModel>().city;
    return Scaffold(
      appBar: AppBar(
        title: const Text('Users'),
        actions: [
          IconButton(
            icon: const Icon(Icons.settings),
            onPressed: () => Navigator.of(context).push(
              MaterialPageRoute<void>(builder: (_) => const SettingsScreen()),
            ),
          ),
        ],
      ),
      floatingActionButton: FloatingActionButton(
        onPressed: () => Navigator.of(
          context,
        ).push(MaterialPageRoute<void>(builder: (_) => const NewUserScreen())),
        child: const Icon(Icons.person_add),
      ),
      body: Column(
        children: [
          if (m.fromCache)
            MaterialBanner(
              content: const Text('Saved data · no connection'),
              actions: [
                TextButton(onPressed: m.load, child: const Text('Retry')),
              ],
            ),
          Expanded(child: _body(m, city)),
        ],
      ),
    );
  }

  Widget _body(UsersModel m, String? city) {
    if (m.loading && m.items.isEmpty) return const LoadingView();
    return switch (m.error) {
      null => UserList(m.visible(city)),
      NoConnectionException() => Offline(onRetry: m.load),
      NotFoundException() || UnauthorizedException() => const AccessError(),
      ServerException(:final status) => ServerError(status, onRetry: m.load),
      BadResponseException() => const GenericError(),
    };
  }
}
