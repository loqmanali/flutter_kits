import 'dart:convert';

/// A fact the top of a call's page can show, in the order it shows them.
enum DevLogCallFact {
  status,
  duration,
  size,
  started,
  url,
  requestId,
  number,
  operation,
}

/// The colours of the code blocks.
enum DevLogCodePalette { light, navy, black }

/// How the tester wants the log drawn. Kept across restarts through
/// `DevLogPersistence`. "Show secrets" is deliberately not here: it is the
/// controller's session-only switch and is never written anywhere.
final class DevLogViewSettings {
  const DevLogViewSettings({
    this.facts = const {
      DevLogCallFact.status,
      DevLogCallFact.duration,
      DevLogCallFact.size,
    },
    this.openResponse = true,
    this.headersOpen = false,
    this.jsonDepth = 3,
    this.textSize = 13,
    this.wrap = true,
    this.palette = DevLogCodePalette.navy,
  });

  /// The values [jsonDepth] and [textSize] may take. [allLevels] is "all".
  static const allLevels = 0;
  static const depths = [1, 2, 3, allLevels];
  static const textSizes = [12, 13, 15];

  final Set<DevLogCallFact> facts;

  /// The side a call's page opens on.
  final bool openResponse;
  final bool headersOpen;

  /// How many levels of a JSON body are open at first.
  final int jsonDepth;
  final int textSize;
  final bool wrap;
  final DevLogCodePalette palette;

  DevLogViewSettings copyWith({
    Set<DevLogCallFact>? facts,
    bool? openResponse,
    bool? headersOpen,
    int? jsonDepth,
    int? textSize,
    bool? wrap,
    DevLogCodePalette? palette,
  }) => DevLogViewSettings(
    facts: facts ?? this.facts,
    openResponse: openResponse ?? this.openResponse,
    headersOpen: headersOpen ?? this.headersOpen,
    jsonDepth: jsonDepth ?? this.jsonDepth,
    textSize: textSize ?? this.textSize,
    wrap: wrap ?? this.wrap,
    palette: palette ?? this.palette,
  );

  String encode() => jsonEncode({
    'facts': [for (final f in facts) f.name],
    'openResponse': openResponse,
    'headersOpen': headersOpen,
    'jsonDepth': jsonDepth,
    'textSize': textSize,
    'wrap': wrap,
    'palette': palette.name,
  });

  /// What [encode] wrote. A missing or unreadable store, and any field of the
  /// wrong shape, falls back to the default.
  static DevLogViewSettings decode(String? stored) {
    const d = DevLogViewSettings();
    Object? json;
    try {
      json = stored == null ? null : jsonDecode(stored);
    } on FormatException {
      return d;
    }
    if (json is! Map) {
      return d;
    }
    final facts = json['facts'];
    final open = json['openResponse'];
    final headers = json['headersOpen'];
    final depth = json['jsonDepth'];
    final size = json['textSize'];
    final wrap = json['wrap'];
    return DevLogViewSettings(
      facts: facts is List
          ? {
              for (final f in DevLogCallFact.values)
                if (facts.contains(f.name)) f,
            }
          : d.facts,
      openResponse: open is bool ? open : d.openResponse,
      headersOpen: headers is bool ? headers : d.headersOpen,
      jsonDepth: depth is int && depths.contains(depth) ? depth : d.jsonDepth,
      textSize: size is int && textSizes.contains(size) ? size : d.textSize,
      wrap: wrap is bool ? wrap : d.wrap,
      palette:
          DevLogCodePalette.values.asNameMap()[json['palette']] ?? d.palette,
    );
  }
}
