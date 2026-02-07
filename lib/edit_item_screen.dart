import 'package:flutter/material.dart';
import 'package:intl/intl.dart';

import 'item_model.dart';
import 'custom_textfield.dart';
import 'firestore_service.dart';

class EditItemScreen extends StatefulWidget {
  final ItemModel item;
  const EditItemScreen({super.key, required this.item});

  @override
  State<EditItemScreen> createState() => _EditItemScreenState();
}

class _EditItemScreenState extends State<EditItemScreen> {
  final _formKey = GlobalKey<FormState>();
  late TextEditingController _title;
  late TextEditingController _desc;

  late String type;
  DateTime? selectedDate;

  final fs = FirestoreService();
  bool loading = false;

  @override
  void initState() {
    super.initState();
    _title = TextEditingController(text: widget.item.title);
    _desc = TextEditingController(text: widget.item.description);
    type = widget.item.type;
    selectedDate = widget.item.date;
  }

  @override
  void dispose() {
    _title.dispose();
    _desc.dispose();
    super.dispose();
  }

  Future<void> pickDate() async {
    final now = DateTime.now();
    final result = await showDatePicker(
      context: context,
      firstDate: DateTime(now.year - 2),
      lastDate: DateTime(now.year + 2),
      initialDate: selectedDate ?? now,
    );

    if (result != null) {
      setState(() => selectedDate = result);
    }
  }

  Future<void> save() async {
    if (!_formKey.currentState!.validate()) return;

    setState(() => loading = true);
    try {
      await fs.updateItem(widget.item.id, {
        "title": _title.text.trim(),
        "description": _desc.text.trim(),
        "type": type,
        "date": selectedDate,
      });

      if (!mounted) return;

      // ✅ IMPORTANT: return true so previous screen refresh
      Navigator.pop(context, true);
    } catch (e) {
      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text("Error: $e")),
      );
    } finally {
      if (mounted) setState(() => loading = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    final dateText = selectedDate == null
        ? "Pick Date"
        : DateFormat("yyyy-MM-dd").format(selectedDate!);

    return Scaffold(
      appBar: AppBar(title: const Text("Edit Item")),
      body: Padding(
        padding: const EdgeInsets.all(16),
        child: Form(
          key: _formKey,
          child: ListView(
            children: [
              CustomTextField(
                controller: _title,
                label: "Title",
                validator: (v) =>
                (v == null || v.trim().isEmpty) ? "Title required" : null,
              ),
              const SizedBox(height: 12),

              CustomTextField(
                controller: _desc,
                label: "Description",
                validator: (v) => (v == null || v.trim().isEmpty)
                    ? "Description required"
                    : null,
              ),
              const SizedBox(height: 12),

              DropdownButtonFormField<String>(
                value: type,
                decoration: const InputDecoration(
                  border: OutlineInputBorder(),
                  labelText: "Type",
                ),
                items: const [
                  DropdownMenuItem(value: "lost", child: Text("Lost")),
                  DropdownMenuItem(value: "found", child: Text("Found")),
                ],
                onChanged: (v) => setState(() => type = v ?? "lost"),
              ),
              const SizedBox(height: 12),

              OutlinedButton.icon(
                onPressed: pickDate,
                icon: const Icon(Icons.calendar_today),
                label: Text(dateText),
              ),
              const SizedBox(height: 16),

              loading
                  ? const Center(child: CircularProgressIndicator())
                  : ElevatedButton(
                onPressed: save,
                child: const Text("Save"),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
