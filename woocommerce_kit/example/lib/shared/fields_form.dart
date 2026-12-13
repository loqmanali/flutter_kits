// spec: WOO-7
import 'package:material_ui/material_ui.dart';
import 'package:woocommerce_kit_example/shared/busy_button.dart';

class Field {
  const Field(
    this.name,
    this.label, {
    this.initial = '',
    this.optional = false,
    this.secret = false,
    this.keyboard,
  });

  final String name;
  final String label;
  final String initial;
  final bool optional;
  final bool secret;
  final TextInputType? keyboard;
}

/// Text fields and a submit button. [onSubmit] gets the trimmed values by name.
class FieldsForm extends StatefulWidget {
  const FieldsForm({
    super.key,
    required this.fields,
    required this.submitLabel,
    required this.onSubmit,
  });

  final List<Field> fields;
  final String submitLabel;
  final Future<void> Function(Map<String, String> values) onSubmit;

  @override
  State<FieldsForm> createState() => _FieldsFormState();
}

class _FieldsFormState extends State<FieldsForm> {
  final _form = GlobalKey<FormState>();
  final _values = <String, String>{};

  Future<void> _submit() async {
    if (!_form.currentState!.validate()) return;
    _form.currentState!.save();
    await widget.onSubmit(_values);
  }

  @override
  Widget build(BuildContext context) => Form(
    key: _form,
    child: Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        for (final field in widget.fields)
          TextFormField(
            key: ValueKey(field.name),
            initialValue: field.initial,
            decoration: InputDecoration(labelText: field.label),
            obscureText: field.secret,
            autocorrect: false,
            enableSuggestions: !field.secret,
            keyboardType: field.keyboard,
            validator: (value) =>
                field.optional || (value?.trim().isNotEmpty ?? false)
                ? null
                : 'Required',
            onSaved: (value) => _values[field.name] = value?.trim() ?? '',
          ),
        const SizedBox(height: 12),
        BusyButton(label: widget.submitLabel, onPressed: _submit),
      ],
    ),
  );
}
