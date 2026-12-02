import 'package:flutter/material.dart';
import 'package:users_api/features/users/widgets/message_view.dart';

class AccessError extends StatelessWidget {
  const AccessError({super.key});

  @override
  Widget build(BuildContext context) => const MessageView(
    icon: Icons.lock_outline,
    text: 'Not found or not allowed.',
  );
}
