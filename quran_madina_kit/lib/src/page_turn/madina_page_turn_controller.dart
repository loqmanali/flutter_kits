import 'package:flutter/foundation.dart';

/// Requests a page turn. One controller belongs to one mounted reader.
class MadinaPageTurnController {
  Future<void> Function(int)? _turn;

  Future<void> next() async => _turn?.call(1);
  Future<void> previous() async => _turn?.call(-1);

  @internal
  void attach(Future<void> Function(int) turn) => _turn = turn;

  @internal
  void detach() => _turn = null;
}
