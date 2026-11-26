import 'package:app_client/app_client.dart';

void main() {
  const fetchQuery = CratestackFetchQuery();
  final selection = AppItemSelection();
  selection.id();
  final listQuery = selection.toListQuery(
    sort: '-id',
    limit: 20,
    offset: 0,
    where: 'published=true',
  );
  final projection = selection.asProjection();

  // Generated model API entry points:
  // - appItems

  // Generated procedures:
  // - listItems(...)
  // - createItem(...)
  // - updateItem(...)
  // - deleteItem(...)

  assert(listQuery.limit == 20);
  assert(fetchQuery.toQueryParameters().isEmpty);
  assert(selection.toFetchQuery().toQueryParameters().isNotEmpty);
  assert(projection.toFetchQuery().toQueryParameters().isNotEmpty);
}
