import '../client.dart';
import '../queries.dart';
import '../runtime.dart';
import 'package:cratestack_annotations/cratestack_annotations.dart';
import 'package:dart_mappable/dart_mappable.dart';
import 'package:fast_immutable_collections/fast_immutable_collections.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:riverpod_annotation/riverpod_annotation.dart';
import 'shared_types.dart';

part 'app_item.g.dart';
part 'app_item.mapper.dart';
part 'app_item.builder.dart';

enum AppItemSortField {
  id('id'),  ownerSub('ownerSub'),  title('title'),  notes('notes'),  status('status'),  createdAt('createdAt'),  updatedAt('updatedAt');
  const AppItemSortField(this.wireName);

  final String wireName;

  static AppItemSortField fromWire(Object? value) {
    final wireName = value as String;
    switch (wireName) {
      case 'id':
        return AppItemSortField.id;
      case 'ownerSub':
        return AppItemSortField.ownerSub;
      case 'title':
        return AppItemSortField.title;
      case 'notes':
        return AppItemSortField.notes;
      case 'status':
        return AppItemSortField.status;
      case 'createdAt':
        return AppItemSortField.createdAt;
      case 'updatedAt':
        return AppItemSortField.updatedAt;
    }
    throw ArgumentError.value(wireName, 'value', 'Unknown AppItemSortField value');
  }

  Object toWire() => wireName;
}

// issue #325: `@MappableClass()` (expanded by `dart_mappable_builder`
// alongside `riverpod_generator` in the same `build_runner` pass) gives
// this class real `operator ==`/`hashCode`/`copyWith` — every generated
// data class needs this under the `riverpod` preset because any of them
// can end up as a `@riverpod` family provider's argument type (see
// `EstimateFocusMinutesArgs` in `procedures.dart`), and riverpod's family
// cache dedupes provider instances by argument *value* equality, not
// identity. `generateMethods: GenerateMethods.equals | GenerateMethods.copy`
// deliberately does NOT ask for `encode`/`decode`/`stringify` — this
// generator already hand-rolls `fromWire`/`toWire` below (different
// method names, so there's no collision either way), and duplicating a
// second, unused `toMap`/`fromMap`/`toJson`/`fromJson` surface per class
// would be pure noise. Relation fields (e.g. `Task.board` -> `Board?`)
// get deep equality "for free": the referenced type is itself a
// `@MappableClass()`-annotated generated class in this same preset, so
// the field-by-field comparison this class's own `==` performs recurses
// into the related type's generated `==` rather than falling back to
// object identity; list-valued relations get the same element-wise
// (not `List.==`/identity) comparison automatically from
// `dart_mappable`'s own list handling.
@MappableClass(generateMethods: GenerateMethods.equals | GenerateMethods.copy)
@CratestackBuilder()
class AppItem with AppItemMappable {
  const AppItem({
this.id,
this.ownerSub,
this.title,
this.notes,
this.status,
this.createdAt,
this.updatedAt,
  });

  final String? id;
  final String? ownerSub;
  final String? title;
  final String? notes;
  final ItemStatus? status;
  final DateTime? createdAt;
  final DateTime? updatedAt;

  factory AppItem.fromWire(CratestackValueMap value) {
    return AppItem(
      id: value['id'] == null ? null : cratestackDecodeUuid(value['id'], 'AppItem.id'),
      ownerSub: value['ownerSub'] == null ? null : value['ownerSub'] as String,
      title: value['title'] == null ? null : value['title'] as String,
      notes: value['notes'] == null ? null : value['notes'] as String,
      status: value['status'] == null ? null : ItemStatus.fromWire(value['status']),
      createdAt: value['createdAt'] == null ? null : DateTime.parse(value['createdAt'] as String),
      updatedAt: value['updatedAt'] == null ? null : DateTime.parse(value['updatedAt'] as String),
    );
  }

  CratestackValueMap toWire() {
    return <String, Object?>{
      'id': id,
      'ownerSub': ownerSub,
      'title': title,
      'notes': notes,
      'status': status?.toWire(),
      'createdAt': createdAt?.toUtc().toIso8601String(),
      'updatedAt': updatedAt?.toUtc().toIso8601String(),
    };
  }
}

// issue #325: `@MappableClass()` (expanded by `dart_mappable_builder`
// alongside `riverpod_generator` in the same `build_runner` pass) gives
// this class real `operator ==`/`hashCode`/`copyWith` — every generated
// data class needs this under the `riverpod` preset because any of them
// can end up as a `@riverpod` family provider's argument type (see
// `EstimateFocusMinutesArgs` in `procedures.dart`), and riverpod's family
// cache dedupes provider instances by argument *value* equality, not
// identity. `generateMethods: GenerateMethods.equals | GenerateMethods.copy`
// deliberately does NOT ask for `encode`/`decode`/`stringify` — this
// generator already hand-rolls `fromWire`/`toWire` below (different
// method names, so there's no collision either way), and duplicating a
// second, unused `toMap`/`fromMap`/`toJson`/`fromJson` surface per class
// would be pure noise. Relation fields (e.g. `Task.board` -> `Board?`)
// get deep equality "for free": the referenced type is itself a
// `@MappableClass()`-annotated generated class in this same preset, so
// the field-by-field comparison this class's own `==` performs recurses
// into the related type's generated `==` rather than falling back to
// object identity; list-valued relations get the same element-wise
// (not `List.==`/identity) comparison automatically from
// `dart_mappable`'s own list handling.
@MappableClass(generateMethods: GenerateMethods.equals | GenerateMethods.copy)
@CratestackBuilder()
class AppItemWhere with AppItemWhereMappable {
  const AppItemWhere({
this.id,
this.ownerSub,
this.title,
this.notes,
this.status,
this.createdAt,
this.updatedAt,
  });

  final UuidFilter? id;
  final StringFilter? ownerSub;
  final StringFilter? title;
  final StringFilter? notes;
  final ItemStatusFilter? status;
  final DateTimeFilter? createdAt;
  final DateTimeFilter? updatedAt;

  factory AppItemWhere.fromWire(CratestackValueMap value) {
    return AppItemWhere(
      id: value['id'] == null ? null : UuidFilter.fromWire(cratestackAsValueMap(value['id'])),
      ownerSub: value['ownerSub'] == null ? null : StringFilter.fromWire(cratestackAsValueMap(value['ownerSub'])),
      title: value['title'] == null ? null : StringFilter.fromWire(cratestackAsValueMap(value['title'])),
      notes: value['notes'] == null ? null : StringFilter.fromWire(cratestackAsValueMap(value['notes'])),
      status: value['status'] == null ? null : ItemStatusFilter.fromWire(cratestackAsValueMap(value['status'])),
      createdAt: value['createdAt'] == null ? null : DateTimeFilter.fromWire(cratestackAsValueMap(value['createdAt'])),
      updatedAt: value['updatedAt'] == null ? null : DateTimeFilter.fromWire(cratestackAsValueMap(value['updatedAt'])),
    );
  }

  CratestackValueMap toWire() {
    return <String, Object?>{
      'id': id?.toWire(),
      'ownerSub': ownerSub?.toWire(),
      'title': title?.toWire(),
      'notes': notes?.toWire(),
      'status': status?.toWire(),
      'createdAt': createdAt?.toWire(),
      'updatedAt': updatedAt?.toWire(),
    };
  }
}

// issue #325: `@MappableClass()` (expanded by `dart_mappable_builder`
// alongside `riverpod_generator` in the same `build_runner` pass) gives
// this class real `operator ==`/`hashCode`/`copyWith` — every generated
// data class needs this under the `riverpod` preset because any of them
// can end up as a `@riverpod` family provider's argument type (see
// `EstimateFocusMinutesArgs` in `procedures.dart`), and riverpod's family
// cache dedupes provider instances by argument *value* equality, not
// identity. `generateMethods: GenerateMethods.equals | GenerateMethods.copy`
// deliberately does NOT ask for `encode`/`decode`/`stringify` — this
// generator already hand-rolls `fromWire`/`toWire` below (different
// method names, so there's no collision either way), and duplicating a
// second, unused `toMap`/`fromMap`/`toJson`/`fromJson` surface per class
// would be pure noise. Relation fields (e.g. `Task.board` -> `Board?`)
// get deep equality "for free": the referenced type is itself a
// `@MappableClass()`-annotated generated class in this same preset, so
// the field-by-field comparison this class's own `==` performs recurses
// into the related type's generated `==` rather than falling back to
// object identity; list-valued relations get the same element-wise
// (not `List.==`/identity) comparison automatically from
// `dart_mappable`'s own list handling.
@MappableClass(generateMethods: GenerateMethods.equals | GenerateMethods.copy)
@CratestackBuilder()
class AppItemOrderByClause with AppItemOrderByClauseMappable {
  const AppItemOrderByClause({
required this.field,
required this.direction,
  });

  final AppItemSortField field;
  final SortDirection direction;

  factory AppItemOrderByClause.fromWire(CratestackValueMap value) {
    return AppItemOrderByClause(
      field: AppItemSortField.fromWire(cratestackRequireWireValue('AppItemOrderByClause', 'field', value['field'])),
      direction: SortDirection.fromWire(cratestackRequireWireValue('AppItemOrderByClause', 'direction', value['direction'])),
    );
  }

  CratestackValueMap toWire() {
    return <String, Object?>{
      'field': field.toWire(),
      'direction': direction.toWire(),
    };
  }
}

// issue #325: `@MappableClass()` (expanded by `dart_mappable_builder`
// alongside `riverpod_generator` in the same `build_runner` pass) gives
// this class real `operator ==`/`hashCode`/`copyWith` — every generated
// data class needs this under the `riverpod` preset because any of them
// can end up as a `@riverpod` family provider's argument type (see
// `EstimateFocusMinutesArgs` in `procedures.dart`), and riverpod's family
// cache dedupes provider instances by argument *value* equality, not
// identity. `generateMethods: GenerateMethods.equals | GenerateMethods.copy`
// deliberately does NOT ask for `encode`/`decode`/`stringify` — this
// generator already hand-rolls `fromWire`/`toWire` below (different
// method names, so there's no collision either way), and duplicating a
// second, unused `toMap`/`fromMap`/`toJson`/`fromJson` surface per class
// would be pure noise. Relation fields (e.g. `Task.board` -> `Board?`)
// get deep equality "for free": the referenced type is itself a
// `@MappableClass()`-annotated generated class in this same preset, so
// the field-by-field comparison this class's own `==` performs recurses
// into the related type's generated `==` rather than falling back to
// object identity; list-valued relations get the same element-wise
// (not `List.==`/identity) comparison automatically from
// `dart_mappable`'s own list handling.
@MappableClass(generateMethods: GenerateMethods.equals | GenerateMethods.copy)
@CratestackBuilder(nonDefaultingListFields: {'orderBy'})
class AppItemFindMany with AppItemFindManyMappable {
  const AppItemFindMany({
this.where,
this.orderBy,
  });

  final AppItemWhere? where;
  final List<AppItemOrderByClause>? orderBy;

  factory AppItemFindMany.fromWire(CratestackValueMap value) {
    return AppItemFindMany(
      where: value['where'] == null ? null : AppItemWhere.fromWire(cratestackAsValueMap(value['where'])),
      orderBy: value['orderBy'] == null ? null : cratestackAsValueList(value['orderBy']).map((item) => AppItemOrderByClause.fromWire(cratestackAsValueMap(item))).toList(growable: false),
    );
  }

  CratestackValueMap toWire() {
    return <String, Object?>{
      'where': where?.toWire(),
      'orderBy': orderBy?.map((item) => item.toWire()).toList(growable: false),
    };
  }
}

class ProjectedAppItem {
  const ProjectedAppItem.fromWire(this._value);

  final CratestackValueMap _value;

  String? get id => _value['id'] == null ? null : cratestackDecodeUuid(_value['id'], 'ProjectedAppItem.id');

  String? get ownerSub => _value['ownerSub'] == null ? null : _value['ownerSub'] as String;

  String? get title => _value['title'] == null ? null : _value['title'] as String;

  String? get notes => _value['notes'] == null ? null : _value['notes'] as String;

  ItemStatus? get status => _value['status'] == null ? null : ItemStatus.fromWire(_value['status']);

  DateTime? get createdAt => _value['createdAt'] == null ? null : DateTime.parse(_value['createdAt'] as String);

  DateTime? get updatedAt => _value['updatedAt'] == null ? null : DateTime.parse(_value['updatedAt'] as String);

}

class AppItemApi {
  const AppItemApi(this._client);

  final AppClientCratestackClient _client;

  Future<IList<AppItem>> list({
    CratestackListQuery? query,
    CratestackCallOptions? options,
  }) async {
    final body = await _client.execute(
      'GET',
      '/app_items',
      queryParameters: query?.toQueryParameters(),
      options: options,
    );
    return cratestackAsValueList(body).map((item) => AppItem.fromWire(cratestackAsValueMap(item))).toIList();
  }

  Future<IList<T>> listView<T>({
    required CratestackProjection<T> projection,
    CratestackListQuery? query,
    CratestackCallOptions? options,
  }) async {
    final body = await _client.execute(
      'GET',
      '/app_items',
      queryParameters: cratestackMergeFetchIntoListQuery(query, projection.toFetchQuery()).toQueryParameters(),
      options: options,
    );
    return cratestackAsValueList(body)
        .map((item) => projection.fromWire(cratestackAsValueMap(item)))
        .toIList();
  }

  Future<AppItem> get(String id, {
    CratestackFetchQuery? query,
    CratestackCallOptions? options,
  }) async {
    final body = await _client.execute(
      'GET',
      '/app_items/$id',
      queryParameters: query?.toQueryParameters(),
      options: options,
    );
    return AppItem.fromWire(cratestackAsValueMap(body));
  }

  Future<T> getView<T>(String id, {
    required CratestackProjection<T> projection,
    CratestackCallOptions? options,
  }) async {
    final body = await _client.execute(
      'GET',
      '/app_items/$id',
      queryParameters: projection.toFetchQuery().toQueryParameters(),
      options: options,
    );
    return projection.fromWire(cratestackAsValueMap(body));
  }



}

final appClientAppItemApiProvider = Provider<AppItemApi>((ref) {
  return ref.watch(appClientClientProvider).appItems;
});

// Issue #302: one `@riverpod` provider per operation, built by watching
// `appClientAppItemApiProvider` — the existing `Provider<AppItemApi>`
// relocated by #301 (right above this block) — never the adapter/client
// providers in `client.dart` directly. Overriding
// `appClientAdapterProvider` alone (the pre-existing adapter
// override point) is enough to change what every provider below does.

// Issue #331: `query` forwards straight to the underlying `XApi`
// method's own `CratestackFetchQuery?`/`CratestackListQuery?` parameter
// — the same fully-featured filter/pagination/sort/field-selection
// builder `rest-queries.dart.j2` already gives the plain, non-Riverpod
// client. Both query classes carry hand-rolled `operator ==`/
// `hashCode` (see `rest-queries.dart.j2`'s own comment) specifically so
// this works as a `@riverpod` family argument: a freshly-constructed
// query with the same values as a previous one must be `==` to it, or
// Riverpod's family cache never dedupes and the provider restarts
// `AsyncLoading` on every rebuild.
@riverpod
Future<AppItem> appItem(
  Ref ref,
  String id, {
  CratestackFetchQuery? query,
}) {
  return ref.watch(appClientAppItemApiProvider).get(id, query: query);
}

@riverpod
Future<IList<AppItem>> appItemList(Ref ref, {
  CratestackListQuery? query,
}) {
  return ref.watch(appClientAppItemApiProvider).list(query: query);
}

// Writes are controllers, not `FutureProvider`s: a mutation isn't a value
// to cache and re-fetch on every listener, it's an action with its own
// loading/error/success lifecycle. `AsyncNotifier`'s `state` gives
// widgets that lifecycle for free (`.isLoading`, `.hasError`, `.value`)
// while the method itself still returns the created/updated/deleted
// record directly for callers that just want the result.



