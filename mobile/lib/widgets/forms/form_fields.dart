import 'package:flutter/material.dart';
import '../../providers/i18n_ext.dart';

class DropdownField<T> extends StatelessWidget {
  final String label;
  final T? value;
  final List<T> items;
  final String Function(T) text;
  final void Function(T?) onChanged;
  const DropdownField({super.key, required this.label, required this.value, required this.items, required this.text, required this.onChanged});

  @override
  Widget build(BuildContext context) {
    final req = context.tr('required');
    return DropdownButtonFormField<T>(
        value: value,
        isExpanded: true,
        decoration: InputDecoration(labelText: label),
        items: [for (final i in items) DropdownMenuItem<T>(value: i, child: Text(text(i)))],
        onChanged: onChanged,
        validator: (v) => v == null ? req : null,
      );
  }
}

class NumberField extends StatelessWidget {
  final TextEditingController controller;
  final String label;
  final String? hint;
  final String? Function(String?)? validator;
  const NumberField({super.key, required this.controller, required this.label, this.hint, this.validator});

  @override
  Widget build(BuildContext context) => TextFormField(
        controller: controller,
        keyboardType: const TextInputType.numberWithOptions(decimal: true),
        decoration: InputDecoration(labelText: label, hintText: hint),
        validator: validator,
      );
}
