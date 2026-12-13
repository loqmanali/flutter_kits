import 'package:material_ui/material_ui.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'core/theme/reader_theme.dart';
import 'features/reader/reader_screen.dart';
import 'features/reader/reader_state.dart';
import 'technical_demo.dart' as technical;

void main() => runApp(const ProviderScope(child: MadinaExampleApp()));
final _routerProvider = Provider<GoRouter>((ref) {
  final router = GoRouter(
    routes: [
      GoRoute(path: '/', builder: (context, state) => const ReaderScreen()),
      GoRoute(
        path: '/technical-demo',
        builder: (context, state) => const technical.ExampleApp(),
      ),
    ],
  );
  ref.onDispose(router.dispose);
  return router;
});

class MadinaExampleApp extends ConsumerWidget {
  const MadinaExampleApp({super.key});
  @override
  Widget build(BuildContext context, WidgetRef ref) => MaterialApp.router(
    debugShowCheckedModeBanner: false,
    locale: const Locale('ar'),
    supportedLocales: const [Locale('ar'), Locale('en')],
    localizationsDelegates: GlobalMaterialLocalizations.delegates,
    theme: ReaderTheme.create(Brightness.light),
    darkTheme: ReaderTheme.create(Brightness.dark),
    themeMode: ref.watch(readerProvider.select((s) => s.themeMode)),
    routerConfig: ref.watch(_routerProvider),
  );
}
