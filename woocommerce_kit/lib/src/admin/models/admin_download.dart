import 'package:woocommerce_kit/src/admin/models/admin_draft.dart';
import 'package:woocommerce_kit/src/core/json_read.dart';

class AdminDownload implements AdminDraft {
  const AdminDownload({this.id, this.name, this.file});

  AdminDownload.fromJson(JsonMap json)
    : id = json.optString('id'),
      name = json.optString('name'),
      file = json.optString('file');

  final String? id;
  final String? name;
  final String? file;

  @override
  Map<String, Object?> toJson() => {'id': ?id, 'name': ?name, 'file': ?file};
}
