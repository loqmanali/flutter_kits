import 'package:flutter/widgets.dart';

/// A label standing at data position [value] on an axis. On the bottom axis
/// it is centred under x = [value]; on the value axis it is centred on the
/// grid line at y = [value].
///
/// A bottom-axis label that carries its [text] and [textStyle] is measured as
/// painted and stepped with its neighbours so none overlaps or is cut at the
/// edge; [child] must then draw exactly that text on one line (vertical
/// padding is fine, horizontal padding is not counted). A label with no
/// [text] is placed as given and never dropped.
@immutable
final class ChartKitAxisLabel {
  const ChartKitAxisLabel(this.value, this.child, {this.text, this.textStyle});
  final double value;
  final Widget child;
  final String? text;
  final TextStyle? textStyle;
}
