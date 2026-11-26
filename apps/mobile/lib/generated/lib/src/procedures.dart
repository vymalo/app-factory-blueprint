import 'client.dart';
import 'models/app_item.dart';
import 'models/shared_types.dart';
import 'package:cratestack_annotations/cratestack_annotations.dart';
import 'package:dart_mappable/dart_mappable.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:riverpod_annotation/riverpod_annotation.dart';
import 'runtime.dart';

part 'procedures.g.dart';
// issue #325: gated (unlike `part_file_name` above) because
// `dart_mappable_builder`, unlike `riverpod_generator`, skips writing a
// part file entirely rather than emitting an empty no-op one when its
// target file has zero `@MappableClass()` classes in it — a schema with
// zero procedures and no procedure-owned nested `type`s would otherwise
// hit a real `uri_does_not_exist` `flutter analyze` error (confirmed
// empirically — see `shared_types.dart.j2`'s identical guard).
part 'procedures.mapper.dart';
// issue #668 phase 2: same gate as `mapper_part_file_name` above, for the
// same reason — `package:cratestack_builder`'s `PartBuilder` writes no
// output file when this source has zero `@CratestackBuilder()`-annotated
// classes.
part 'procedures.builder.dart';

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
class ListItemsArgs with ListItemsArgsMappable {
  const ListItemsArgs({
required this.args,
  });

  final ListItemsInput args;

  factory ListItemsArgs.fromWire(CratestackValueMap value) {
    return ListItemsArgs(
      args: ListItemsInput.fromWire(cratestackAsValueMap(cratestackRequireWireValue('ListItemsArgs', 'args', value['args']))),
    );
  }

  CratestackValueMap toWire() {
    return <String, Object?>{
      'args': args.toWire(),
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
class CreateItemArgs with CreateItemArgsMappable {
  const CreateItemArgs({
required this.args,
  });

  final CreateItemInput args;

  factory CreateItemArgs.fromWire(CratestackValueMap value) {
    return CreateItemArgs(
      args: CreateItemInput.fromWire(cratestackAsValueMap(cratestackRequireWireValue('CreateItemArgs', 'args', value['args']))),
    );
  }

  CratestackValueMap toWire() {
    return <String, Object?>{
      'args': args.toWire(),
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
class UpdateItemArgs with UpdateItemArgsMappable {
  const UpdateItemArgs({
required this.args,
  });

  final UpdateItemInput args;

  factory UpdateItemArgs.fromWire(CratestackValueMap value) {
    return UpdateItemArgs(
      args: UpdateItemInput.fromWire(cratestackAsValueMap(cratestackRequireWireValue('UpdateItemArgs', 'args', value['args']))),
    );
  }

  CratestackValueMap toWire() {
    return <String, Object?>{
      'args': args.toWire(),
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
class DeleteItemArgs with DeleteItemArgsMappable {
  const DeleteItemArgs({
required this.args,
  });

  final DeleteItemInput args;

  factory DeleteItemArgs.fromWire(CratestackValueMap value) {
    return DeleteItemArgs(
      args: DeleteItemInput.fromWire(cratestackAsValueMap(cratestackRequireWireValue('DeleteItemArgs', 'args', value['args']))),
    );
  }

  CratestackValueMap toWire() {
    return <String, Object?>{
      'args': args.toWire(),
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
class CreateItemInput with CreateItemInputMappable {
  const CreateItemInput({
required this.title,
this.notes,
  });

  final String title;
  final String? notes;

  factory CreateItemInput.fromWire(CratestackValueMap value) {
    return CreateItemInput(
      title: cratestackRequireWireValue('CreateItemInput', 'title', value['title']) as String,
      notes: value['notes'] == null ? null : value['notes'] as String,
    );
  }

  CratestackValueMap toWire() {
    return <String, Object?>{
      'title': title,
      'notes': notes,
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
class DeleteItemInput with DeleteItemInputMappable {
  const DeleteItemInput({
required this.id,
  });

  final String id;

  factory DeleteItemInput.fromWire(CratestackValueMap value) {
    return DeleteItemInput(
      id: cratestackDecodeUuid(cratestackRequireWireValue('DeleteItemInput', 'id', value['id']), 'DeleteItemInput.id'),
    );
  }

  CratestackValueMap toWire() {
    return <String, Object?>{
      'id': id,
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
class DeleteItemResult with DeleteItemResultMappable {
  const DeleteItemResult({
required this.deleted,
required this.id,
  });

  final bool deleted;
  final String id;

  factory DeleteItemResult.fromWire(CratestackValueMap value) {
    return DeleteItemResult(
      deleted: cratestackRequireWireValue('DeleteItemResult', 'deleted', value['deleted']) as bool,
      id: cratestackDecodeUuid(cratestackRequireWireValue('DeleteItemResult', 'id', value['id']), 'DeleteItemResult.id'),
    );
  }

  CratestackValueMap toWire() {
    return <String, Object?>{
      'deleted': deleted,
      'id': id,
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
class ListItemsInput with ListItemsInputMappable {
  const ListItemsInput({
this.status,
  });

  final ItemStatus? status;

  factory ListItemsInput.fromWire(CratestackValueMap value) {
    return ListItemsInput(
      status: value['status'] == null ? null : ItemStatus.fromWire(value['status']),
    );
  }

  CratestackValueMap toWire() {
    return <String, Object?>{
      'status': status?.toWire(),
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
class UpdateItemInput with UpdateItemInputMappable {
  const UpdateItemInput({
required this.id,
this.title,
this.notes,
this.status,
  });

  final String id;
  final String? title;
  final String? notes;
  final ItemStatus? status;

  factory UpdateItemInput.fromWire(CratestackValueMap value) {
    return UpdateItemInput(
      id: cratestackDecodeUuid(cratestackRequireWireValue('UpdateItemInput', 'id', value['id']), 'UpdateItemInput.id'),
      title: value['title'] == null ? null : value['title'] as String,
      notes: value['notes'] == null ? null : value['notes'] as String,
      status: value['status'] == null ? null : ItemStatus.fromWire(value['status']),
    );
  }

  CratestackValueMap toWire() {
    return <String, Object?>{
      'id': id,
      'title': title,
      'notes': notes,
      'status': status?.toWire(),
    };
  }
}

class ProceduresApi {
  const ProceduresApi(this._client);

  final AppClientCratestackClient _client;

  Future<List<AppItem>> listItems(ListItemsArgs args, {
    CratestackCallOptions? options,
  }) async {
    final body = await _client.execute(
      'POST',
      '/\$procs/listItems',
      body: args.toWire(),
      options: options,
    );
    return cratestackAsValueList(cratestackRequireWireValue('Procedure', 'listItems', body)).map((item) => AppItem.fromWire(cratestackAsValueMap(item))).toList(growable: false);
  }

  Future<AppItem> createItem(CreateItemArgs args, {
    CratestackCallOptions? options,
  }) async {
    final body = await _client.execute(
      'POST',
      '/\$procs/createItem',
      body: args.toWire(),
      options: options,
    );
    return AppItem.fromWire(cratestackAsValueMap(cratestackRequireWireValue('Procedure', 'createItem', body)));
  }

  Future<AppItem> updateItem(UpdateItemArgs args, {
    CratestackCallOptions? options,
  }) async {
    final body = await _client.execute(
      'POST',
      '/\$procs/updateItem',
      body: args.toWire(),
      options: options,
    );
    return AppItem.fromWire(cratestackAsValueMap(cratestackRequireWireValue('Procedure', 'updateItem', body)));
  }

  Future<DeleteItemResult> deleteItem(DeleteItemArgs args, {
    CratestackCallOptions? options,
  }) async {
    final body = await _client.execute(
      'POST',
      '/\$procs/deleteItem',
      body: args.toWire(),
      options: options,
    );
    return DeleteItemResult.fromWire(cratestackAsValueMap(cratestackRequireWireValue('Procedure', 'deleteItem', body)));
  }

}

final appClientProceduresApiProvider = Provider<ProceduresApi>((ref) {
  return ref.watch(appClientClientProvider).procedures;
});

// Issue #302: one `@riverpod` provider per procedure, built by watching
// `appClientProceduresApiProvider` (declared above) — the
// same existing DI provider `ProceduresApi`'s own methods already go
// through. Query-kind procedures get a plain `Future`-returning function
// (mirrors a model's `get`/`list` providers); mutation-kind procedures
// get a controller class (mirrors a model's create/update/delete
// controllers) — see `model_providers.dart.j2`'s header comment for why
// writes aren't forced into the same shape as reads.
@riverpod
Future<List<AppItem>> listItems(Ref ref, ListItemsArgs args) {
  return ref.watch(appClientProceduresApiProvider).listItems(args);
}

@riverpod
class CreateItemController extends _$CreateItemController {
  @override
  FutureOr<AppItem?> build() => null;

  Future<AppItem> createItem(CreateItemArgs args) async {
    state = const AsyncValue.loading();
    try {
      final result = await ref.read(appClientProceduresApiProvider).createItem(args);
      state = AsyncValue.data(result);
      return result;
    } catch (error, stackTrace) {
      state = AsyncValue.error(error, stackTrace);
      rethrow;
    }
  }
}

@riverpod
class UpdateItemController extends _$UpdateItemController {
  @override
  FutureOr<AppItem?> build() => null;

  Future<AppItem> updateItem(UpdateItemArgs args) async {
    state = const AsyncValue.loading();
    try {
      final result = await ref.read(appClientProceduresApiProvider).updateItem(args);
      state = AsyncValue.data(result);
      return result;
    } catch (error, stackTrace) {
      state = AsyncValue.error(error, stackTrace);
      rethrow;
    }
  }
}

@riverpod
class DeleteItemController extends _$DeleteItemController {
  @override
  FutureOr<DeleteItemResult?> build() => null;

  Future<DeleteItemResult> deleteItem(DeleteItemArgs args) async {
    state = const AsyncValue.loading();
    try {
      final result = await ref.read(appClientProceduresApiProvider).deleteItem(args);
      state = AsyncValue.data(result);
      return result;
    } catch (error, stackTrace) {
      state = AsyncValue.error(error, stackTrace);
      rethrow;
    }
  }
}

