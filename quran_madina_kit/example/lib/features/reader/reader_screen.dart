import 'dart:math' as math;
import 'package:material_ui/material_ui.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:quran_madina_kit/quran_madina_kit.dart';
import '../../core/theme/reader_space.dart';
import '../../core/theme/reader_palette.dart';
import 'reader_heading.dart';
import 'reader_state.dart';

class ReaderScreen extends ConsumerStatefulWidget {
  const ReaderScreen({super.key});
  @override
  ConsumerState<ReaderScreen> createState() => _ReaderScreenState();
}

class _ReaderScreenState extends ConsumerState<ReaderScreen> {
  final _turn = MadinaPageTurnController();
  @override
  Widget build(BuildContext context) {
    final settings = ref.watch(readerProvider),
        manifest = ref.watch(readerManifestProvider);
    final theme = Theme.of(context),
        palette = theme.extension<ReaderPalette>()!;
    return MadinaScope(
      config: MadinaConfig(font: settings.font),
      child: Scaffold(
        body: SafeArea(
          child: Center(
            child: ConstrainedBox(
              constraints: const BoxConstraints(maxWidth: ReaderSpace.maxWidth),
              child: Padding(
                padding: const EdgeInsets.symmetric(
                  horizontal: ReaderSpace.large,
                ),
                child: Column(
                  children: [
                    ReaderHeading(page: settings.page, manifest: manifest),
                    Expanded(
                      child: LayoutBuilder(
                        builder: (context, limits) {
                          final width = math.min(
                            limits.maxWidth,
                            limits.maxHeight * ReaderSpace.pageRatio,
                          );
                          return Center(
                            child: SizedBox(
                              width: width,
                              child: AspectRatio(
                                aspectRatio: ReaderSpace.pageRatio,
                                child: DecoratedBox(
                                  decoration: BoxDecoration(
                                    color: palette.paper,
                                    border: Border.all(color: palette.frame),
                                  ),
                                  child: Padding(
                                    padding: const EdgeInsets.all(
                                      ReaderSpace.small,
                                    ),
                                    child: DecoratedBox(
                                      decoration: BoxDecoration(
                                        border: Border.all(
                                          color: palette.frame,
                                        ),
                                      ),
                                      child: Padding(
                                        padding: const EdgeInsets.all(
                                          ReaderSpace.small,
                                        ),
                                        child: MadinaPageTurnView(
                                          page: settings.page,
                                          onPageChanged: ref
                                              .read(readerProvider.notifier)
                                              .page,
                                          controller: _turn,
                                          paperColor: palette.paper,
                                          reverseColor: palette.reverse,
                                          padding: const EdgeInsets.all(
                                            ReaderSpace.small,
                                          ),
                                        ),
                                      ),
                                    ),
                                  ),
                                ),
                              ),
                            ),
                          );
                        },
                      ),
                    ),
                    const SizedBox(height: ReaderSpace.small),
                    Semantics(
                      label: 'الصفحة ${arabicNumber(settings.page)}',
                      child: Text(
                        arabicNumber(settings.page),
                        style: theme.textTheme.titleMedium,
                      ),
                    ),
                    const SizedBox(height: ReaderSpace.small),
                    Row(
                      mainAxisAlignment: MainAxisAlignment.spaceBetween,
                      children: [
                        TextButton(
                          onPressed: settings.page > 1 ? _turn.previous : null,
                          child: const Row(
                            mainAxisSize: MainAxisSize.min,
                            children: [
                              Icon(
                                Icons.chevron_right,
                                textDirection: TextDirection.ltr,
                              ),
                              Text('السابقة'),
                            ],
                          ),
                        ),
                        FilledButton(
                          onPressed: settings.page < 604 ? _turn.next : null,
                          child: const Row(
                            mainAxisSize: MainAxisSize.min,
                            children: [
                              Text('التالية'),
                              Icon(
                                Icons.chevron_left,
                                textDirection: TextDirection.ltr,
                              ),
                            ],
                          ),
                        ),
                      ],
                    ),
                    const SizedBox(height: ReaderSpace.medium),
                  ],
                ),
              ),
            ),
          ),
        ),
      ),
    );
  }
}
