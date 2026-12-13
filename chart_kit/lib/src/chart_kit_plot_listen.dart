import 'package:material_ui/material_ui.dart';

/// A [LayoutBuilder] that also rebuilds when [listenable] notifies; with none
/// (zoom and pan off) it is the plain [LayoutBuilder] and nothing listens.
final class ChartKitPlotListen extends StatelessWidget {
  const ChartKitPlotListen({
    required this.listenable,
    required this.builder,
    super.key,
  });

  final Listenable? listenable;
  final LayoutWidgetBuilder builder;

  @override
  Widget build(BuildContext context) {
    final source = listenable;
    return source == null
        ? LayoutBuilder(builder: builder)
        : ListenableBuilder(
            listenable: source,
            builder: (context, _) => LayoutBuilder(builder: builder),
          );
  }
}
