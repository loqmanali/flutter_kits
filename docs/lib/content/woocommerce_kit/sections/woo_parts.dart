// spec: WOO-7
import 'package:material_ui/material_ui.dart';

/// One titled block of a woocommerce_kit page: heading, then its children with
/// a fixed rhythm, so every page is spaced the same way.
class WooSection extends StatelessWidget {
  const WooSection({super.key, required this.title, required this.children});

  final String title;
  final List<Widget> children;

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(title, style: Theme.of(context).textTheme.headlineSmall),
        const SizedBox(height: 12),
        for (final child in children) ...[child, const SizedBox(height: 16)],
        const SizedBox(height: 16),
      ],
    );
  }
}

/// A body paragraph, with the line height the other pages use.
class WooParagraph extends StatelessWidget {
  const WooParagraph(this.text, {super.key});

  final String text;

  @override
  Widget build(BuildContext context) {
    return Text(
      text,
      style: Theme.of(context).textTheme.bodyMedium?.copyWith(height: 1.6),
    );
  }
}

/// A short list of facts. Each item is a row, so a long line wraps under its
/// own bullet rather than under the bullet of the line above.
class WooBullets extends StatelessWidget {
  const WooBullets(this.items, {super.key});

  final List<String> items;

  @override
  Widget build(BuildContext context) {
    final style = Theme.of(context).textTheme.bodyMedium?.copyWith(height: 1.6);
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        for (final item in items)
          Padding(
            padding: const EdgeInsetsDirectional.only(bottom: 6),
            child: Row(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text('•  ', style: style),
                Expanded(child: Text(item, style: style)),
              ],
            ),
          ),
      ],
    );
  }
}
