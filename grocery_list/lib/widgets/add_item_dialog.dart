import 'package:flutter/material.dart';
import '../models/grocery_item.dart';

class AddItemDialog extends StatefulWidget {
  final Function(String name, int quantity, GroceryCategory category) onAdd;

  const AddItemDialog({super.key, required this.onAdd});

  @override
  State<AddItemDialog> createState() => _AddItemDialogState();
}

class _AddItemDialogState extends State<AddItemDialog> {
  final _nameController = TextEditingController();
  final _quantityController = TextEditingController(text: '1');
  GroceryCategory _selectedCategory = GroceryCategory.other;

  void _submit() {
    if (_nameController.text.isNotEmpty) {
      widget.onAdd(
        _nameController.text,
        int.tryParse(_quantityController.text) ?? 1,
        _selectedCategory,
      );
      Navigator.pop(context);
    }
  }

  @override
  Widget build(BuildContext context) {
    return AlertDialog(
      title: const Text('Додати товар'),
      content: SingleChildScrollView(
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            TextField(
              controller: _nameController,
              decoration: const InputDecoration(labelText: 'Назва товару'),
              autofocus: true,
              textCapitalization: TextCapitalization.sentences,
            ),
            const SizedBox(height: 10),
            TextField(
              controller: _quantityController,
              decoration: const InputDecoration(labelText: 'Кількість'),
              keyboardType: TextInputType.number,
            ),
            const SizedBox(height: 10),
            DropdownButton<GroceryCategory>(
              value: _selectedCategory,
              isExpanded: true,
              onChanged: (GroceryCategory? newValue) {
                setState(() {
                  _selectedCategory = newValue!;
                });
              },
              items: GroceryCategory.values.map((GroceryCategory cat) {
                return DropdownMenuItem(
                  value: cat,
                  child: Row(
                    children: [
                      Icon(Icons.circle, color: cat.color, size: 12),
                      const SizedBox(width: 8),
                      Text(cat.nameUK),
                    ],
                  ),
                );
              }).toList(),
            ),
          ],
        ),
      ),
      actions: [
        TextButton(
          onPressed: () => Navigator.pop(context),
          child: const Text('Скасувати'),
        ),
        ElevatedButton(
          onPressed: _submit,
          child: const Text('Додати'),
        ),
      ],
    );
  }
}