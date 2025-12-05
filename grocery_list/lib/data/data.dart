import '../models/grocery_item.dart';

List<GroceryItem> getExampleItems() {
  return [
    GroceryItem(
      id: '101',
      name: 'Авокадо Хаас',
      quantity: 3,
      category: GroceryCategory.produce,
      createdAt: DateTime.now().subtract(const Duration(hours: 1)),
      isBought: false,
      imagePath: 'https://cdn-icons-png.flaticon.com/512/6866/6866549.png',
    ),
    GroceryItem(
      id: '102',
      name: 'Французький багет',
      quantity: 2,
      category: GroceryCategory.bakery,
      createdAt: DateTime.now().subtract(const Duration(hours: 2)),
      isBought: true, // Вже куплено
      imagePath: 'https://cdn-icons-png.flaticon.com/512/3014/3014520.png',
    ),
    GroceryItem(
      id: '103',
      name: 'Фермерське молоко',
      quantity: 1,
      category: GroceryCategory.dairy,
      createdAt: DateTime.now().subtract(const Duration(minutes: 30)),
      isBought: false,
    ),
    GroceryItem(
      id: '104',
      name: 'Куряче філе',
      quantity: 1,
      category: GroceryCategory.meat,
      createdAt: DateTime.now().subtract(const Duration(hours: 5)),
      isBought: false,
      imagePath: 'https://cdn-icons-png.flaticon.com/512/10701/10701550.png',
    ),
  ];
}