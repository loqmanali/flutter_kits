import 'package:woocommerce_kit/src/admin/models/admin_draft.dart';
import 'package:woocommerce_kit/src/core/json_read.dart';

/// Give [id] for an image of the media library, or [src] to upload one.
class AdminImage implements AdminDraft {
  const AdminImage({this.id, this.src, this.name, this.alt});

  AdminImage.fromJson(JsonMap json)
    : id = json.optInt('id'),
      src = json.optString('src'),
      name = json.optString('name'),
      alt = json.optString('alt');

  final int? id;
  final String? src;
  final String? name;
  final String? alt;

  @override
  Map<String, Object?> toJson() => {
    'id': ?id,
    'src': ?src,
    'name': ?name,
    'alt': ?alt,
  };
}
