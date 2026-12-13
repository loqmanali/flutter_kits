/// Consecutive failed refreshes per dataset, shared by every reader of the
/// dataset (two screens on `notes` count one failed attempt once, because the
/// refresh itself is shared). A success resets it.
class FailureTally {
  final _counts = <String, int>{};

  int count(String wire) => _counts[wire] ?? 0;

  void failed(String wire) => _counts[wire] = count(wire) + 1;

  void succeeded(String wire) => _counts.remove(wire);
}
