import 'package:app_client/app_client.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:app_mobile/app.g.dart';

/// Served at `/items`: lists [AppItem] records via the generated CrateStack client.
class ItemsPage extends ConsumerWidget {
  const ItemsPage({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final itemsAsync = ref.watch(
      listItemsProvider(const ListItemsArgs(args: ListItemsInput())),
    );

    return Scaffold(
      appBar: AppBar(
        title: const Text('Items'),
        leading: IconButton(
          icon: const Icon(Icons.arrow_back),
          onPressed: () => const HomeRoute().go(context),
        ),
      ),
      body: itemsAsync.when(
        data: (items) => items.isEmpty
            ? const Center(child: Text('No items yet'))
            : ListView.builder(
                itemCount: items.length,
                itemBuilder: (context, index) {
                  final item = items[index];
                  return ListTile(
                    title: Text(item.title ?? 'Untitled'),
                    subtitle: Text(item.notes ?? ''),
                    trailing: Text(item.status?.wireName ?? 'active'),
                  );
                },
              ),
        loading: () => const Center(child: CircularProgressIndicator()),
        error: (err, _) => Center(
          child: Padding(
            padding: const EdgeInsets.all(16),
            child: Text('Unable to load items: $err'),
          ),
        ),
      ),
    );
  }
}
