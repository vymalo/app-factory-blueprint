import 'package:flutter/material.dart';
import 'package:app_mobile/app.g.dart';

/// Served at `/`: page.dart in lib/app/ is the home page.
class HomePage extends StatelessWidget {
  const HomePage({super.key});

  @override
  Widget build(BuildContext context) => Center(
    child: Column(
      mainAxisSize: MainAxisSize.min,
      children: [
        const Text('App Factory Blueprint'),
        const SizedBox(height: 12),
        FilledButton(
          onPressed: () => const ItemsRoute().go(context),
          child: const Text('View Items'),
        ),
        TextButton(
          onPressed: () => const AboutRoute().go(context),
          child: const Text('About'),
        ),
      ],
    ),
  );
}
