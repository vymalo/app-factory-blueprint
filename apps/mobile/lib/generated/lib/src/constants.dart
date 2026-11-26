import 'dart:convert';
import 'dart:typed_data';

/// Hex-encoded SHA-256 of the `.cstack` schema source this client was
/// generated from (issue #178). Sent as `x-cratestack-schema-sha` on
/// every outgoing request so the server-side drift-detection middleware
/// (`cratestack-axum::schema_fingerprint`) can warn when a client and
/// server were generated from different copies of the schema — it never
/// rejects a request, only logs. `null` when the generator wasn't given
/// a schema hash (e.g. this crate used as a library directly, bypassing
/// `cratestack generate-dart`), in which case every runtime adapter
/// omits the header entirely rather than sending an empty value.
// The nullable type below is structurally correct across the space of
// possible generator configs (see the doc comment above) even though it's
// provably non-null for this one generated instance — narrowing it would
// break the no-hash case, which is a real, exercised code path.
// ignore: unnecessary_nullable_for_final_variable_declarations
const String? cratestackSchemaSha256 = '267bb6373bea34b16fced0c6bb64b04bac7aba0acca5241395edfa0292cf7d61';

/// Per-op contract digests (binding version 2, cratestack#1123): what a
/// signed request to each op binds into its COSE AAD, keyed like the Rust
/// client's `OP_CONTRACTS` (the RPC op id, or `<METHOD> <route template>` on
/// REST, plus `batch` for `transport rpc`), as lowercase hex. Computed by the
/// same `cratestack_core` function the Rust macros call, so the two cannot
/// disagree. The unsigned runtime does not read them; a sealer does.
const Map<String, String> cratestackOpContracts = <String, String>{
  'GET /app_items': 'd4d93a38419928d9f335cec286f9b7d5f1ce1830be54aaea76124097bcf2b5e1',
  'GET /app_items/{id}': '8536d6c8690503328e854e8ba8bf88b3968a8696ff71c0f3fde0dd2a3c81d6a4',
  'POST /\$procs/createItem': '84074ebd5a9c9efc12c5671e179b48b5697b9f483926a1f5b87f14ba4f218ab8',
  'POST /\$procs/deleteItem': '6447174f8c1243eaca1ccc6a4ce65798f25a868d3d860c60205c1ce53eb344d1',
  'POST /\$procs/listItems': '5ee45057949b593bba4117c6c5425fe311893281b11a79313c09f15e2fa38a39',
  'POST /\$procs/updateItem': '2f0491cd4343cb18bd8b7f879d60e6514b045784964dd8bbd6afd15d87f2b6fe',
};

/// Hex of the whole-contract digest: moves when any op's contract does.
const String cratestackClientContractSha256 = '0f3e628c2db047575e51470f2b89ac11b3c09359f9a0c532bd4f32eec1bb7cf3';

/// The compact wire key tables of every op (`docs/design/compact-wire-keys.md`),
/// the artifact `createCompactKeys` of `package:cratestack_cbor` reads. Only a
/// client that opts into compact keys touches it:
///
/// ```dart
/// final keys = await createCompactKeys(cratestackKeyTables);
/// final hooks = CratestackCompactHooks(
///   toCompact: keys.toCompact,
///   fromCompact: keys.fromCompact,
///   selector: keys.selector,
/// );
/// ```
final Uint8List cratestackKeyTables = base64Decode(
  'gwGNjmljcmVhdGVkQXQAYmlkAGVub3RlcwBob3duZXJTdWIAZnN0YXR1cwBldGl0bGUAaXVwZGF0ZWRBdACOaWNyZWF0ZWRBdABiaWQAZW5vdGVzAGhvd25lclN1YgBmc3RhdHVzAGV0aXRsZQBpdXBkYXRlZEF0AIRlbm90ZXMAZXRpdGxlAIJkYXJncwOCYmlkAIRnZGVsZXRlZABiaWQAgmRhcmdzBY5pY3JlYXRlZEF0AGJpZABlbm90ZXMAaG93bmVyU3ViAGZzdGF0dXMAZXRpdGxlAGl1cGRhdGVkQXQAgmZzdGF0dXMAgmRhcmdzCY5pY3JlYXRlZEF0AGJpZABlbm90ZXMAaG93bmVyU3ViAGZzdGF0dXMAZXRpdGxlAGl1cGRhdGVkQXQAiGJpZABlbm90ZXMAZnN0YXR1cwBldGl0bGUAgmRhcmdzDIaEbkdFVCAvYXBwX2l0ZW1zWCDU2To4QZko2fM1zsKG+bfV8c4YML5Uqup2EkCXvPK14QCCAAGEc0dFVCAvYXBwX2l0ZW1zL3tpZH1YIIU21shpBQMyjoVOi6i/iLOWioaW/3HA8/3g3So8gdakAAGEd1BPU1QgLyRwcm9jcy9jcmVhdGVJdGVtWCCEB069Wpye/BLFZx4Xm0i1aXufSDkmofW4fxS6TyGKuAQChHdQT1NUIC8kcHJvY3MvZGVsZXRlSXRlbVggZEcXT4wSQ+rKHMxqTOZXmPJaho09hgxgIFwc5T6zRNEHBoR2UE9TVCAvJHByb2NzL2xpc3RJdGVtc1ggXuRQV5SbWTu6QRfGxUJf4xGJMoGxGnkxPAnxXi+jijkKggAIhHdQT1NUIC8kcHJvY3MvdXBkYXRlSXRlbVggLwSRzUNDyxi9i3+HnWDmUUsEV4SWTdi71q/RXYfytv4NCw==',
);

abstract final class AppItemFieldNames {
  static const String id = 'id';
  static const String ownerSub = 'ownerSub';
  static const String title = 'title';
  static const String notes = 'notes';
  static const String status = 'status';
  static const String createdAt = 'createdAt';
  static const String updatedAt = 'updatedAt';
}

abstract final class AppItemIncludeNames {
  static const List<String> values = <String>[];
}

