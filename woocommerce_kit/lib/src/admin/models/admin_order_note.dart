import 'package:woocommerce_kit/src/core/json_read.dart';

class AdminOrderNote {
  AdminOrderNote.fromJson(JsonMap json)
    : id = json.reqInt('id'),
      author = json.text('author'),
      note = json.text('note'),
      dateCreated = json.optString('date_created'),
      dateCreatedGmt = json.optString('date_created_gmt'),
      customerNote = json.flag('customer_note'),
      raw = json;

  final int id;
  final String author;
  final String note;
  final String? dateCreated;
  final String? dateCreatedGmt;

  /// Shown to the customer, who is notified of it.
  final bool customerNote;

  /// The object as sent, for anything not typed.
  final JsonMap raw;
}
