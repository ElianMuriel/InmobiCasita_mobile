import 'package:flutter/material.dart';

class ResourceFormModal extends StatefulWidget {
  const ResourceFormModal({
    super.key,
    required this.title,
    required this.fields,
    this.initialData,
    required this.onSave,
  });

  final String title;
  final List<FormFieldConfig> fields;
  final Map<String, dynamic>? initialData;
  final Future<bool> Function(Map<String, dynamic> data) onSave;

  @override
  State<ResourceFormModal> createState() => _ResourceFormModalState();
}

class _ResourceFormModalState extends State<ResourceFormModal> {
  final _formKey = GlobalKey<FormState>();
  final Map<String, dynamic> _formData = {};
  bool _loading = false;

  @override
  void initState() {
    super.initState();
    if (widget.initialData != null) {
      _formData.addAll(widget.initialData!);
    }
    for (final field in widget.fields) {
      _formData.putIfAbsent(field.key, () => '');
    }
  }

  Future<void> _handleSave() async {
    if (!_formKey.currentState!.validate()) return;
    setState(() => _loading = true);
    final ok = await widget.onSave(_formData);
    if (!mounted) return;
    setState(() => _loading = false);
    if (ok) Navigator.of(context).pop(true);
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: Text(widget.title),
        actions: [
          if (_loading)
            const Padding(
              padding: EdgeInsets.all(16),
              child: SizedBox(
                width: 20,
                height: 20,
                child: CircularProgressIndicator(strokeWidth: 2),
              ),
            )
          else
            TextButton(
              onPressed: _handleSave,
              child: const Text('Guardar'),
            ),
        ],
      ),
      body: Form(
        key: _formKey,
        child: ListView(
          padding: const EdgeInsets.all(16),
          children: widget.fields.map((field) {
            return Padding(
              padding: const EdgeInsets.only(bottom: 16),
              child: TextFormField(
                initialValue: _formData[field.key]?.toString() ?? '',
                decoration: InputDecoration(
                  labelText: field.label,
                  hintText: field.hint,
                  border: const OutlineInputBorder(),
                ),
                enabled: !_loading,
                maxLines: field.multiline ? 3 : 1,
                keyboardType: field.keyboardType,
                validator: field.validator,
                onSaved: (value) => _formData[field.key] = value ?? '',
                onChanged: (value) => _formData[field.key] = value,
              ),
            );
          }).toList(),
        ),
      ),
    );
  }
}

class FormFieldConfig {
  const FormFieldConfig({
    required this.key,
    required this.label,
    this.hint,
    this.validator,
    this.multiline = false,
    this.keyboardType,
  });

  final String key;
  final String label;
  final String? hint;
  final String? Function(String?)? validator;
  final bool multiline;
  final TextInputType? keyboardType;
}