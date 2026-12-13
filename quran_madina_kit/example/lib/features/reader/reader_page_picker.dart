import 'package:material_ui/material_ui.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import '../../core/theme/reader_space.dart';
import 'reader_state.dart';

class ReaderPagePicker extends ConsumerStatefulWidget {
  const ReaderPagePicker({super.key});
  @override
  ConsumerState<ReaderPagePicker> createState() => _ReaderPagePickerState();
}

class _ReaderPagePickerState extends ConsumerState<ReaderPagePicker> {
  late final TextEditingController _controller;
  String? _error;
  @override
  void initState() {
    super.initState();
    _controller = TextEditingController(
      text: ref.read(readerProvider).page.toString(),
    );
  }

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  void _go() {
    final normalized = _controller.text.replaceAllMapped(
      RegExp('[٠-٩]'),
      (m) => '٠١٢٣٤٥٦٧٨٩'.indexOf(m[0]!).toString(),
    );
    final page = int.tryParse(normalized);
    if (page == null || page < 1 || page > 604) {
      setState(() => _error = 'أدخل رقمًا من ١ إلى ٦٠٤');
      return;
    }
    ref.read(readerProvider.notifier).page(page);
    context.pop();
  }

  @override
  Widget build(BuildContext context) => Row(
    crossAxisAlignment: CrossAxisAlignment.start,
    children: [
      Expanded(
        child: TextField(
          controller: _controller,
          keyboardType: TextInputType.number,
          textInputAction: TextInputAction.go,
          onSubmitted: (_) => _go(),
          decoration: InputDecoration(
            labelText: 'الانتقال إلى صفحة',
            helperText: 'من ١ إلى ٦٠٤',
            errorText: _error,
          ),
        ),
      ),
      const SizedBox(width: ReaderSpace.medium),
      FilledButton(onPressed: _go, child: const Text('انتقال')),
    ],
  );
}
