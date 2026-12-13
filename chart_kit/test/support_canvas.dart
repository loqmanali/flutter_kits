import 'package:flutter/rendering.dart';

/// Records every canvas call as text, and keeps the paints it was given.
final class RecordingCanvas implements Canvas {
  final log = <String>[];
  final paints = <Paint>[];
  final paths = <Path>[];
  final calls = <(String, List<Object?>)>[];

  String _arg(Object? a) {
    if (a is Paint) {
      paints.add(a);
      return 'Paint(${a.color.toARGB32()},${a.strokeWidth},${a.style},'
          '${a.shader == null ? '' : 'shader'})';
    }
    if (a is Path) {
      paths.add(a);
      return 'Path${a.getBounds()}';
    }
    return '$a';
  }

  @override
  dynamic noSuchMethod(Invocation i) {
    final name = i.memberName.toString();
    calls.add((name, i.positionalArguments));
    log.add('$name(${i.positionalArguments.map(_arg).join(',')})');
    return null;
  }
}

/// Counts canvas calls by name.
final class CountingCanvas implements Canvas {
  final calls = <String, int>{};
  int get total => calls.values.fold(0, (a, b) => a + b);

  @override
  dynamic noSuchMethod(Invocation i) {
    calls.update(i.memberName.toString(), (v) => v + 1, ifAbsent: () => 1);
    return null;
  }
}
