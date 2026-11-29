import 'dart:async';

import 'package:connectivity_kit/connectivity_kit.dart';

class FakeRadio implements RadioSource {
  FakeRadio({this.up = true});

  bool up;
  final controller = StreamController<bool>.broadcast();

  @override
  Future<bool> current() async => up;

  @override
  Stream<bool> get changes => controller.stream;

  void emit(bool value) {
    up = value;
    controller.add(value);
  }
}

/// Answers per host from [codes] (null = no response); [hang] holds every
/// probe until [release] completes it with [codes].
class FakeProber implements Prober {
  final codes = <String, int?>{};
  final calls = <Uri>[];
  bool hang = false;
  Completer<void>? _gate;
  bool closed = false;

  int callsTo(String host) => calls.where((u) => u.host == host).length;

  void release() => _gate?.complete();

  @override
  Future<int?> probe(Uri url, Duration timeout) async {
    calls.add(url);
    if (hang) {
      _gate ??= Completer<void>();
      await _gate!.future;
    }
    return codes[url.host];
  }

  @override
  void close() => closed = true;
}
