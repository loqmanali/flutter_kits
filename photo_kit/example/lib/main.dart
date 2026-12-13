// Run `flutter create .` here once to add the platform folders, then add the
// Info.plist strings from the kit's README before trying it on iOS.
import 'package:material_ui/material_ui.dart';
import 'package:photo_kit/photo_kit.dart';

void main() => runApp(const MaterialApp(home: _Demo()));

class _Demo extends StatefulWidget {
  const _Demo();

  @override
  State<_Demo> createState() => _DemoState();
}

class _DemoState extends State<_Demo> {
  final ValueNotifier<List<String>> _photos = ValueNotifier(const []);

  @override
  void dispose() {
    _photos.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('photo_kit')),
      body: Padding(
        padding: const EdgeInsets.all(16),
        child: ValueListenableBuilder<List<String>>(
          valueListenable: _photos,
          builder: (context, paths, _) => PhotoPickerField(
            paths: paths,
            onChanged: (next) => _photos.value = next,
            maxPhotos: 5,
            title: 'Add photo',
            subtitle: 'Optional. Up to 5 pictures.',
          ),
        ),
      ),
    );
  }
}
