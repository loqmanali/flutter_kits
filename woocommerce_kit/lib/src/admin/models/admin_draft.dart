/// What a create or an update sends. Only the fields that are not null are
/// sent, so an update leaves the rest alone.
///
/// To clear a value give an empty one: `''` for text, prices and dates, `[]`
/// for lists, `0` for limits and ids. The docs do not describe clearing; anything
/// these cannot express goes through the client's `request`.
abstract interface class AdminDraft {
  Map<String, Object?> toJson();
}

List<Map<String, Object?>>? draftListJson(List<AdminDraft>? drafts) =>
    drafts == null ? null : [for (final draft in drafts) draft.toJson()];
