import 'package:connectivity_plus/connectivity_plus.dart';

/// "Is any network radio up?" - the only thing the kit takes from the OS.
/// It does not prove the internet works; that is the prober's job.
abstract class RadioSource {
  Future<bool> current();
  Stream<bool> get changes;
}

/// [RadioSource] backed by `connectivity_plus`.
class ConnectivityPlusRadio implements RadioSource {
  ConnectivityPlusRadio([Connectivity? connectivity])
    : _connectivity = connectivity ?? Connectivity();

  final Connectivity _connectivity;

  static bool _up(List<ConnectivityResult> r) =>
      r.any((e) => e != ConnectivityResult.none);

  @override
  Future<bool> current() async => _up(await _connectivity.checkConnectivity());

  @override
  Stream<bool> get changes => _connectivity.onConnectivityChanged.map(_up);
}
