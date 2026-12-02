import 'package:flutter/material.dart';

import '../../../core/api/api_exception.dart';
import '../users_model.dart';
import 'access_error.dart';
import 'empty_view.dart';
import 'generic_error.dart';
import 'loading_view.dart';
import 'offline.dart';
import 'server_error.dart';
import 'user_list.dart';

class UsersBody extends StatelessWidget {
  const UsersBody({super.key, required this.model, required this.city});

  final UsersModel model;
  final String? city;

  @override
  Widget build(BuildContext context) {
    final m = model;
    if (m.loading && m.items.isEmpty) return const LoadingView();
    return switch (m.error) {
      null when m.visible(city).isEmpty => const EmptyView(),
      null => UserList(m.visible(city)),
      NoConnectionException() => Offline(onRetry: m.load),
      NotFoundException() || UnauthorizedException() => const AccessError(),
      ServerException(:final status) => ServerError(status, onRetry: m.load),
      BadResponseException() => const GenericError(),
    };
  }
}
