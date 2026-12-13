// spec: WOO-7, WOO-5
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';
import 'package:woocommerce_kit_example/shared/async_view.dart';
import 'package:woocommerce_kit_example/shared/busy_button.dart';
import 'package:woocommerce_kit_example/shared/paged_notifier.dart';
import 'package:woocommerce_kit_example/shared/run_action.dart';

class PagedList<T> extends StatelessWidget {
  const PagedList({
    super.key,
    required this.value,
    required this.onRetry,
    required this.onMore,
    required this.emptyText,
    required this.itemBuilder,
  });

  final AsyncValue<Paged<T>> value;
  final VoidCallback onRetry;
  final Future<void> Function() onMore;
  final String emptyText;
  final Widget Function(T item) itemBuilder;

  @override
  Widget build(BuildContext context) => AsyncView(
    value: value,
    onRetry: onRetry,
    builder: (paged) => paged.items.isEmpty
        ? Center(child: Text(emptyText))
        : ListView.builder(
            itemCount: paged.items.length + (paged.hasMore ? 1 : 0),
            itemBuilder: (context, index) => index < paged.items.length
                ? itemBuilder(paged.items[index])
                : Center(
                    child: BusyButton(
                      label: 'Load more',
                      onPressed: () => runAction(context, onMore),
                    ),
                  ),
          ),
  );
}
