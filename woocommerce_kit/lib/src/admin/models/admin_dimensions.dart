import 'package:woocommerce_kit/src/admin/models/admin_draft.dart';
import 'package:woocommerce_kit/src/core/json_read.dart';

class AdminDimensions implements AdminDraft {
  const AdminDimensions({this.length, this.width, this.height});

  AdminDimensions.fromJson(JsonMap json)
    : length = json.optString('length'),
      width = json.optString('width'),
      height = json.optString('height');

  final String? length;
  final String? width;
  final String? height;

  @override
  Map<String, Object?> toJson() => {
    'length': ?length,
    'width': ?width,
    'height': ?height,
  };
}
