import 'package:fespalier/fespalier.dart';
import 'package:flutter/material.dart';

/// The app around the router: theme, title, locales. The generated main() builds it
/// (lib/app.main.g.dart) and gives it the router.
class App extends StatelessWidget {
  const App({super.key, required this.router});

  final GoRouter router;

  @override
  Widget build(BuildContext context) =>
      MaterialApp.router(title: 'app_mobile', routerConfig: router);
}
