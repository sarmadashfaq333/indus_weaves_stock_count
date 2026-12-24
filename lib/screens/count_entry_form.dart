import 'package:flutter/material.dart';
import 'package:hive_flutter/hive_flutter.dart';
import '../models/item.dart';
import '../models/count_line.dart';

class CountEntryForm extends StatefulWidget {
  final String sessionId;
  const CountEntryForm({super.key, required this.sessionId});

  @override
  State<CountEntryForm> createState() => _CountEntryFormState();
}

class _CountEntryFormState extends State<CountEntryForm> {
  final _formKey = GlobalKey<FormState>();
  String? _selectedItemId;
  final _qtyController = TextEditingController();

  Future<void> _save() async {
    if (!_formKey.currentState!.validate()) return;

    final lineBox = Hive.box<CountLine>('count_lines');

    final duplicate = lineBox.values.any(
          (l) => l.sessionId == widget.sessionId && l.itemId == _selectedItemId,
    );
    if (duplicate) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
            content: Text('This item is already counted in this session.')),
      );
      return;
    }

    final qty = double.parse(_qtyController.text);
    final line = CountLine(
      id: 'LINE-${DateTime.now().millisecondsSinceEpoch}',
      sessionId: widget.sessionId,
      itemId: _selectedItemId!,
      countedQty: qty,
      updatedAt: DateTime.now(),
    );

    await lineBox.add(line);

    if (!mounted) return;
    Navigator.pop(context);
  }

  @override
  Widget build(BuildContext context) {
    final itemBox = Hive.box<Item>('items');
    return Scaffold(
      appBar: AppBar(title: const Text('Add Count Line')),
      body: Padding(
        padding: const EdgeInsets.all(16.0),
        child: Form(
          key: _formKey,
          child: Column(
            children: [
              DropdownButtonFormField<String>(
                decoration: const InputDecoration(labelText: 'Item'),
                value: _selectedItemId,
                items: itemBox.values
                    .map((item) => DropdownMenuItem(
                  value: item.id,
                  child: Text('${item.name} (${item.unit})'),
                ))
                    .toList(),
                onChanged: (v) => setState(() => _selectedItemId = v),
                validator: (v) => v == null ? 'Please select an item' : null,
              ),
              const SizedBox(height: 16),
              TextFormField(
                controller: _qtyController,
                decoration: const InputDecoration(labelText: 'Quantity'),
                keyboardType: TextInputType.number,
                validator: (v) {
                  if (v == null || v.isEmpty) return 'Please enter quantity';
                  final num = double.tryParse(v);
                  if (num == null) return 'Please enter a valid number';
                  if (num < 0) return 'Quantity cannot be negative';
                  return null;
                },
              ),
              const SizedBox(height: 24),
              ElevatedButton(
                onPressed: _save,
                child: const Text('Save Line'),
              ),
            ],
          ),
        ),
      ),
    );
  }
}