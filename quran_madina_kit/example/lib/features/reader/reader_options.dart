import 'package:material_ui/material_ui.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import '../../core/theme/reader_space.dart';
import 'reader_state.dart';
import 'reader_page_picker.dart';

class ReaderOptions extends ConsumerWidget {
  const ReaderOptions({super.key});
  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final settings = ref.watch(readerProvider);
    return SafeArea(
      child: SingleChildScrollView(
        padding: const EdgeInsets.all(ReaderSpace.large),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            Text(
              'خيارات القراءة',
              style: Theme.of(context).textTheme.titleLarge,
            ),
            const SizedBox(height: ReaderSpace.large),
            DropdownButtonFormField<String>(
              initialValue: settings.font,
              decoration: const InputDecoration(labelText: 'خط المصحف'),
              items: const [
                DropdownMenuItem(value: 'Hafs', child: Text('حفص')),
                DropdownMenuItem(value: 'Uthman', child: Text('عثمان')),
                DropdownMenuItem(
                  value: 'Amiri Quran',
                  child: Text('أميري قرآن'),
                ),
                DropdownMenuItem(
                  value: 'Amiri Quran Colored',
                  child: Text('أميري قرآن ملوّن'),
                ),
                DropdownMenuItem(value: 'me_quran', child: Text('خط القرآن')),
              ],
              onChanged: (value) {
                if (value != null) {
                  ref.read(readerProvider.notifier).font(value);
                }
              },
            ),
            const SizedBox(height: ReaderSpace.large),
            Text('المظهر', style: Theme.of(context).textTheme.titleMedium),
            const SizedBox(height: ReaderSpace.small),
            SegmentedButton<ThemeMode>(
              segments: const [
                ButtonSegment(value: ThemeMode.light, label: Text('فاتح')),
                ButtonSegment(value: ThemeMode.dark, label: Text('داكن')),
                ButtonSegment(value: ThemeMode.system, label: Text('النظام')),
              ],
              selected: {settings.themeMode},
              onSelectionChanged: (m) =>
                  ref.read(readerProvider.notifier).mode(m.first),
            ),
            const SizedBox(height: ReaderSpace.large),
            const ReaderPagePicker(),
            const SizedBox(height: ReaderSpace.large),
            TextButton(
              onPressed: () {
                context.pop();
                context.push('/technical-demo');
              },
              child: const Text('فتح النموذج التقني السابق'),
            ),
            FilledButton(
              onPressed: () => context.pop(),
              child: const Text('تم'),
            ),
          ],
        ),
      ),
    );
  }
}
