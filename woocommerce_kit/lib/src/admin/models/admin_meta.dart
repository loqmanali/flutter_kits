import 'package:woocommerce_kit/src/admin/models/admin_draft.dart';
import 'package:woocommerce_kit/src/core/json_read.dart';

/// A meta data entry. [value] is whatever JSON the store holds. Give [id] to
/// change an existing entry.
class AdminMeta implements AdminDraft {
  const AdminMeta({this.id, this.key, this.value});

  AdminMeta.fromJson(JsonMap json)
    : id = json.optInt('id'),
      key = json.optString('key'),
      value = json['value'];

  final int? id;
  final String? key;
  final Object? value;

  @override
  Map<String, Object?> toJson() => {'id': ?id, 'key': ?key, 'value': ?value};
}
