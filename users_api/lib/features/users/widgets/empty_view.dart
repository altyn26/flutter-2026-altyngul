import 'package:flutter/material.dart';

import 'message_view.dart';

class EmptyView extends StatelessWidget {
  const EmptyView({super.key});

  @override
  Widget build(BuildContext context) => const MessageView(
    icon: Icons.person_search,
    text: 'No users here.\nTry another city in Settings.',
  );
}
