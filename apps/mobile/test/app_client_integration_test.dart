import 'package:app_client/app_client.dart';
import 'package:app_mobile/app/items/page.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';

class _RecordingAdapter implements CratestackClientAdapter {
  final requests = <CratestackRequest>[];
  final optionsList = <CratestackCallOptions?>[];

  @override
  Future<Object?> execute(
    CratestackRequest request, {
    CratestackCallOptions? options,
  }) async {
    requests.add(request);
    optionsList.add(options);
    if (request.path.endsWith('/listItems')) {
      return <Object?>[
        <String, Object?>{
          'id': '01936c00-0000-7000-8000-000000000001',
          'ownerSub': 'user-1',
          'title': 'Starter Item',
          'notes': 'Wired via Fespalier v0.26.0',
          'status': 'active',
          'createdAt': '2026-11-26T00:00:00Z',
          'updatedAt': '2026-11-26T00:00:00Z',
        },
      ];
    }
    return <String, Object?>{
      'id': '01936c00-0000-7000-8000-000000000002',
      'ownerSub': 'user-1',
      'title': 'Created Item',
      'notes': null,
      'status': 'active',
      'createdAt': '2026-11-26T00:00:00Z',
      'updatedAt': '2026-11-26T00:00:00Z',
    };
  }
}

void main() {
  testWidgets('ItemsPage renders AppItem list from generated CrateStack client', (tester) async {
    final adapter = _RecordingAdapter();
    await tester.pumpWidget(
      ProviderScope(
        overrides: [
          appClientAdapterProvider.overrideWithValue(adapter),
          appClientBasePathProvider.overrideWithValue(''),
        ],
        child: const MaterialApp(home: ItemsPage()),
      ),
    );
    await tester.pumpAndSettle();

    expect(find.text('Starter Item'), findsOneWidget);
    expect(find.text('Wired via Fespalier v0.26.0'), findsOneWidget);
    expect(adapter.requests.single.path, r'/$procs/listItems');
  });

  test('createItem forwards Idempotency-Key option through generated client', () async {
    final adapter = _RecordingAdapter();
    final container = ProviderContainer(
      overrides: [
        appClientAdapterProvider.overrideWithValue(adapter),
        appClientBasePathProvider.overrideWithValue(''),
      ],
    );
    addTearDown(container.dispose);

    final client = container.read(appClientClientProvider);
    final created = await client.procedures.createItem(
      const CreateItemArgs(args: CreateItemInput(title: 'Created Item')),
      options: const CratestackCallOptions(idempotencyKey: 'mobile-key-1'),
    );

    expect(created.title, 'Created Item');
    expect(adapter.requests.single.path, r'/$procs/createItem');
    expect(adapter.optionsList.single?.idempotencyKey, 'mobile-key-1');
  });
}
