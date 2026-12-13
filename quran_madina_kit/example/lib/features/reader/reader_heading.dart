import 'package:material_ui/material_ui.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../../core/theme/reader_space.dart';
import 'reader_options.dart';
import 'reader_state.dart';

class ReaderHeading extends StatelessWidget {
  const ReaderHeading({super.key, required this.page, required this.manifest});
  final int page;
  final AsyncValue<Map<String, dynamic>> manifest;
  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context), data = manifest.asData?.value;
    final pages = data?['pages'] as List<dynamic>?,
        suras = data?['suras'] as List<dynamic>?;
    final sura = pages == null
        ? null
        : (pages[page - 1] as List<dynamic>)[0] as int;
    final name = sura == null
        ? 'مصحف المدينة'
        : (suras![sura] as List<dynamic>)[0] as String;
    final juz = data?['juz'] as List<dynamic>?;
    var part = 1;
    if (juz != null) {
      for (var i = 0; i < juz.length; i++) {
        if ((juz[i] as List<dynamic>)[2] as int <= page) part = i + 1;
      }
    }
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: ReaderSpace.medium),
      child: Column(
        children: [
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Expanded(child: Text(name, style: theme.textTheme.titleLarge)),
              IconButton.outlined(
                tooltip: 'خيارات القراءة',
                onPressed: () => showModalBottomSheet<void>(
                  context: context,
                  isScrollControlled: true,
                  builder: (context) => const Padding(
                    padding: EdgeInsets.only(bottom: ReaderSpace.large),
                    child: ReaderOptions(),
                  ),
                ),
                icon: const Icon(Icons.text_fields),
              ),
            ],
          ),
          const SizedBox(height: ReaderSpace.medium),
          const Divider(height: 1),
          const SizedBox(height: ReaderSpace.small),
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Text(
                'الجزء ${arabicNumber(part)}',
                style: theme.textTheme.bodyMedium,
              ),
              Text('مصحف المدينة', style: theme.textTheme.bodyMedium),
            ],
          ),
          if (manifest.hasError)
            TextButton(
              onPressed: () {
                ProviderScope.containerOf(
                  context,
                ).invalidate(readerManifestProvider);
              },
              child: const Text('تعذّر تحميل الفهرس · إعادة المحاولة'),
            ),
        ],
      ),
    );
  }
}
