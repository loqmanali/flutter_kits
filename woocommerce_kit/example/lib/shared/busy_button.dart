// spec: WOO-7
import 'package:material_ui/material_ui.dart';

/// Disabled while its action runs, so an order is not placed twice.
class BusyButton extends StatefulWidget {
  const BusyButton({super.key, required this.label, required this.onPressed});

  final String label;

  /// Null disables the button.
  final Future<void> Function()? onPressed;

  @override
  State<BusyButton> createState() => _BusyButtonState();
}

class _BusyButtonState extends State<BusyButton> {
  final _busy = ValueNotifier(false);

  Future<void> _run() async {
    _busy.value = true;
    try {
      await widget.onPressed!();
    } finally {
      if (mounted) _busy.value = false;
    }
  }

  @override
  void dispose() {
    _busy.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) => ValueListenableBuilder(
    valueListenable: _busy,
    builder: (context, busy, _) => FilledButton(
      onPressed: busy || widget.onPressed == null ? null : _run,
      child: Text(widget.label),
    ),
  );
}
