/// What a create or an update sends. Only the fields that are not null are
/// sent, so an update leaves the rest alone.
///
/// To clear a value give an empty one: `''` for text, prices and dates, `[]`
/// for lists, `0` for limits and ids. Tried on WooCommerce 10.6.1, where the
/// exceptions are order lines (see `AdminOrderDraft`), a product's brands (send
/// `[AdminTermRef(id: 0)]`) and its categories, where `[]` leaves the default
/// one. Anything these cannot express goes through the client's `request`.
abstract interface class AdminDraft {
  Map<String, Object?> toJson();
}

List<Map<String, Object?>>? draftListJson(List<AdminDraft>? drafts) =>
    drafts == null ? null : [for (final draft in drafts) draft.toJson()];
