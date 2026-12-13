// spec: WOO-7, WOO-5
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:woocommerce_kit/store.dart';

/// The pages loaded so far.
class Paged<T> {
  const Paged(this.items, this.page, this.totalPages);

  final List<T> items;
  final int page;
  final int totalPages;

  bool get hasMore => page < totalPages;
}

/// Any list of the kit, one page at a time.
class PagedNotifier<T> extends AsyncNotifier<Paged<T>> {
  PagedNotifier(this._fetch);

  final Future<WooPage<T>> Function(int page) _fetch;

  @override
  Future<Paged<T>> build() => _load(1, []);

  Future<Paged<T>> _load(int page, List<T> before) async {
    final result = await _fetch(page);
    return Paged([...before, ...result.items], page, result.totalPages);
  }

  Future<void> loadMore() async {
    final current = state.value;
    if (current == null || !current.hasMore) return;
    final next = await _load(current.page + 1, current.items);
    if (ref.mounted) state = AsyncData(next);
  }

  /// Puts [item] where [matches] is true.
  void replace(bool Function(T old) matches, T item) {
    final current = state.value;
    if (current == null) return;
    state = AsyncData(
      Paged(
        [for (final old in current.items) matches(old) ? item : old],
        current.page,
        current.totalPages,
      ),
    );
  }
}
