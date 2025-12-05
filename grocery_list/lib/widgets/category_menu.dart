import 'package:flutter/material.dart';
import '../models/grocery_item.dart';

class CategoryMenu extends StatelessWidget {
  final GroceryCategory selectedCategory;
  final Function(GroceryCategory) onCategorySelected;

  const CategoryMenu({
    super.key,
    required this.selectedCategory,
    required this.onCategorySelected,
  });

  @override
  Widget build(BuildContext context) {
    final categories = GroceryCategory.values;

    return SizedBox(
      height: 50,
      child: ListView.builder(
        scrollDirection: Axis.horizontal,
        padding: const EdgeInsets.symmetric(horizontal: 10),
        itemCount: categories.length,
        itemBuilder: (context, index) {
          final cat = categories[index];
          final isSelected = cat == selectedCategory;

          return Padding(
            padding: const EdgeInsets.only(right: 8.0),
            child: ChoiceChip(
              label: Text(
                cat.nameUK,
                style: TextStyle(
                  color: isSelected ? Colors.white : Colors.black,
                  fontWeight: isSelected ? FontWeight.bold : FontWeight.normal,
                ),
              ),
              selected: isSelected,
              selectedColor: cat.color,
              backgroundColor: Colors.grey[200],
              showCheckmark: false, 
              avatar: isSelected 
                  ? null 
                  : Icon(Icons.circle, color: cat.color, size: 12),
              onSelected: (bool selected) {
                if (selected) {
                  onCategorySelected(cat);
                }
              },
              shape: RoundedRectangleBorder(
                borderRadius: BorderRadius.circular(20),
                side: BorderSide(
                  color: isSelected ? cat.color : Colors.transparent,
                ),
              ),
            ),
          );
        },
      ),
    );
  }
}