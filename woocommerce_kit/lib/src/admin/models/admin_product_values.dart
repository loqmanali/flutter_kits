import 'package:woocommerce_kit/src/admin/models/admin_draft.dart';
import 'package:woocommerce_kit/src/core/html_entities.dart';
import 'package:woocommerce_kit/src/core/json_read.dart';

/// A category, tag or brand of a product, written by its [id].
class AdminTermRef implements AdminDraft {
  const AdminTermRef({this.id}) : name = null, slug = null;

  AdminTermRef.fromJson(JsonMap json)
    : id = json.optInt('id'),
      name = json.optText('name'),
      slug = json.optString('slug');

  final int? id;

  // Read-only: never sent.
  final String? name;
  final String? slug;

  @override
  Map<String, Object?> toJson() => {'id': ?id};
}

class AdminProductAttribute implements AdminDraft {
  const AdminProductAttribute({
    this.id,
    this.name,
    this.position,
    this.visible,
    this.variation,
    this.options,
  });

  AdminProductAttribute.fromJson(JsonMap json)
    : id = json.optInt('id'),
      name = json.optString('name'),
      position = json.optInt('position'),
      visible = json['visible'] == null ? null : json.flag('visible'),
      variation = json['variation'] == null ? null : json.flag('variation'),
      // wc/v3 sends the names of global terms entity-encoded.
      options = json['options'] == null
          ? null
          : [for (final term in json.strings('options')) unescapeHtml(term)];

  final int? id;
  final String? name;
  final int? position;
  final bool? visible;
  final bool? variation;
  final List<String>? options;

  @override
  Map<String, Object?> toJson() => {
    'id': ?id,
    'name': ?name,
    'position': ?position,
    'visible': ?visible,
    'variation': ?variation,
    'options': ?options,
  };
}

/// The chosen term of an attribute: a variation's own, or a product's default.
class AdminAttributeOption implements AdminDraft {
  const AdminAttributeOption({this.id, this.name, this.option});

  AdminAttributeOption.fromJson(JsonMap json)
    : id = json.optInt('id'),
      name = json.optString('name'),
      option = json.optText('option');

  final int? id;
  final String? name;
  final String? option;

  @override
  Map<String, Object?> toJson() => {
    'id': ?id,
    'name': ?name,
    'option': ?option,
  };
}
