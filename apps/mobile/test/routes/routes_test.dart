// Written by `fsp test` from lib/app/: don't edit it, run `fsp test` again.
// dart format off
// ignore_for_file: type=lint, unused_import
//
// A widget smoke test per route: each opens the route at a sample URL with pumpRouter and
// waits, on the test's fake clock, until its page is on screen. No setup file: the tests boot
// without provider overrides.

import 'package:fespalier/testing.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:app_mobile/app.g.dart';
import 'package:app_mobile/app/page.dart' as _i0;
import 'package:app_mobile/app/about/page.dart' as _i1;
import 'package:app_mobile/app/items/page.dart' as _i2;

void main() {
  testWidgets(
    '/ at /',
    (tester) => smokeTestRoute(
      tester,
      '/',
      AppRoutes.router(
        initialLocation: '/',
      ),
      page: find.byType(
        _i0.HomePage,
      ),
    ),
  );
  testWidgets(
    '/about at /about',
    (tester) => smokeTestRoute(
      tester,
      '/about',
      AppRoutes.router(
        initialLocation: '/about',
      ),
      page: find.byType(
        _i1.AboutPage,
      ),
    ),
  );
  testWidgets(
    '/items at /items',
    (tester) => smokeTestRoute(
      tester,
      '/items',
      AppRoutes.router(
        initialLocation: '/items',
      ),
      page: find.byType(
        _i2.ItemsPage,
      ),
    ),
  );
}
