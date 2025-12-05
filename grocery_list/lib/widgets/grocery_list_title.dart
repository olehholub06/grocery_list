import 'package:flutter/material.dart';
import '../models/grocery_item.dart';

class GroceryListTile extends StatelessWidget {
  final GroceryItem item;
  final VoidCallback onToggle;
  final VoidCallback onDelete;

  const GroceryListTile({
    super.key,
    required this.item,
    required this.onToggle,
    required this.onDelete,
  });

  @override
  Widget build(BuildContext context) {
    return Dismissible(
      key: Key(item.id),
      background: Container(
        color: Colors.red,
        alignment: Alignment.centerRight,
        padding: const EdgeInsets.only(right: 20),
        child: const Icon(Icons.delete, color: Colors.white),
      ),
      direction: DismissDirection.endToStart,
      onDismissed: (direction) => onDelete(),
      child: Card(
        elevation: 2,
        margin: const EdgeInsets.symmetric(horizontal: 10, vertical: 5),
        child: ListTile(


    leading: CircleAvatar(
    backgroundColor: item.category.color.withOpacity(0.2),
    backgroundImage: item.imagePath != null 
      ? NetworkImage(item.imagePath!) 
      : null,
  child: item.imagePath == null
      ? Icon(Icons.local_grocery_store, color: item.category.color, size: 20)
      : null,
),
          title: Text(
            item.name,
            style: TextStyle(
              decoration: item.isBought ? TextDecoration.lineThrough : null,
              color: item.isBought ? Colors.grey : Colors.black,
            ),
          ),
          subtitle: Text('${item.category.nameUK} • ${item.quantity} шт.'),
          trailing: Checkbox(
            value: item.isBought,
            activeColor: Colors.teal,
            onChanged: (bool? value) => onToggle(),
          ),
        ),
      ),
    );
  }
}