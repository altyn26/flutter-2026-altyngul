import 'package:flutter/material.dart';
import 'package:users_api/features/users/widgets/message_view.dart';

class GenericError extends StatelessWidget {
  const GenericError({super.key});

  @override
  Widget build(BuildContext context) => const MessageView(
    icon: Icons.bug_report_outlined,
    text: 'Unexpected response from the server.\nPlease report this bug.',
  );
}
