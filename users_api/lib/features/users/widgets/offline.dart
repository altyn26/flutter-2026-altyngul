import 'package:flutter/material.dart';
import 'package:users_api/features/users/widgets/message_view.dart';

class Offline extends StatelessWidget {
  const Offline({super.key, required this.onRetry});

  final VoidCallback onRetry;

  @override
  Widget build(BuildContext context) => MessageView(
    icon: Icons.wifi_off,
    text: 'No connection.\nCheck your network and try again.',
    onRetry: onRetry,
  );
}
