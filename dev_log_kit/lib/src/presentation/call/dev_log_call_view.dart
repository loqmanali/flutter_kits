import 'package:flutter/widgets.dart';

import '../controller_exports.dart';
import 'dev_log_code_doc.dart';

/// A line a search can land on: a header row or a line of the body.
typedef DevLogSpot = ({bool header, int index});

/// What the tester did to the page of one call: the side, what is open, and
/// the search. Immutable; [DevLogCallView] replaces it.
@immutable
final class DevLogCallState {
  const DevLogCallState({
    required this.response,
    this.headersOpen,
    this.bodyOpen = true,
    this.toggled = const {},
    this.finding = false,
    this.matches = const [],
    this.match = 0,
    this.pivot,
    this.jumps = 0,
  });

  final bool response;

  /// Null follows the setting.
  final bool? headersOpen;
  final bool bodyOpen;

  /// The JSON nodes turned the other way from the open depth.
  final Set<int> toggled;
  final bool finding;
  final List<DevLogSpot> matches;
  final int match;

  /// The line the page is anchored on after a search.
  final DevLogSpot? pivot;

  /// Grows with every jump, so the page scrolls again to the same line.
  final int jumps;

  DevLogSpot? get found =>
      finding && matches.isNotEmpty ? matches[match] : null;

  DevLogCallState copyWith({
    bool? headersOpen,
    bool? bodyOpen,
    Set<int>? toggled,
    bool? finding,
    List<DevLogSpot>? matches,
    int? match,
    DevLogSpot? pivot,
    int? jumps,
  }) => DevLogCallState(
    response: response,
    headersOpen: headersOpen ?? this.headersOpen,
    bodyOpen: bodyOpen ?? this.bodyOpen,
    toggled: toggled ?? this.toggled,
    finding: finding ?? this.finding,
    matches: matches ?? this.matches,
    match: match ?? this.match,
    pivot: pivot ?? this.pivot,
    jumps: jumps ?? this.jumps,
  );
}

/// The state of one call's page, and the parsed body it shows.
final class DevLogCallView extends ValueNotifier<DevLogCallState> {
  DevLogCallView({required bool response})
    : super(DevLogCallState(response: response));

  /// The text of the search field.
  final TextEditingController query = TextEditingController();

  String? _text;
  bool _json = false;
  DevLogCodeDoc? _doc;

  /// The lines of [body], parsed once per text.
  DevLogCodeDoc doc(CapturedBody body) {
    final json = body.kind == BodyKind.json;
    if (_doc == null || !identical(_text, body.text) || _json != json) {
      _text = body.text;
      _json = json;
      _doc = DevLogCodeDoc.parse(body.text, json: json);
    }
    return _doc!;
  }

  void side({required bool response}) {
    if (response != value.response) {
      // The search belongs to the side it was made on.
      query.clear();
      value = DevLogCallState(response: response);
    }
  }

  void headers({required bool open}) =>
      value = value.copyWith(headersOpen: open);

  void body({required bool open}) => value = value.copyWith(bodyOpen: open);

  void fold(int line) {
    final toggled = {...value.toggled};
    if (!toggled.remove(line)) {
      toggled.add(line);
    }
    value = value.copyWith(toggled: toggled);
  }

  void openFind() => value = value.copyWith(finding: true);

  void closeFind() {
    query.clear();
    value = value.copyWith(finding: false, matches: const []);
  }

  /// Searches the side on show, folded nodes included, and goes to the first
  /// hit. [headers] and [body] are the texts as drawn.
  void find(
    String query, {
    required List<String> headers,
    required List<String> body,
    required int depth,
  }) {
    final q = query.trim().toLowerCase();
    final matches = <DevLogSpot>[
      if (q.isNotEmpty) ...[
        for (var i = 0; i < headers.length; i++)
          if (headers[i].toLowerCase().contains(q)) (header: true, index: i),
        for (var i = 0; i < body.length; i++)
          if (body[i].toLowerCase().contains(q)) (header: false, index: i),
      ],
    ];
    value = value.copyWith(matches: matches, match: 0);
    _go(depth);
  }

  /// The next hit ([by] 1) or the one before (-1), around the ends.
  void step(int by, {required int depth}) {
    final n = value.matches.length;
    if (n == 0) {
      return;
    }
    value = value.copyWith(match: (value.match + by) % n);
    _go(depth);
  }

  @override
  void dispose() {
    query.dispose();
    super.dispose();
  }

  /// Opens what hides the current hit and anchors the page on it.
  void _go(int depth) {
    final spot = value.found;
    if (spot == null) {
      return;
    }
    final doc = _doc;
    value = value.copyWith(
      headersOpen: spot.header ? true : null,
      bodyOpen: spot.header ? null : true,
      toggled: spot.header || doc == null
          ? null
          : doc.reveal(spot.index, depth, value.toggled),
      pivot: spot,
      jumps: value.jumps + 1,
    );
  }
}
