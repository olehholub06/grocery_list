import 'package:shared_preferences/shared_preferences.dart';
import 'dart:convert';
import '../models/grocery_item.dart';

class StorageService {
  static const String _key = 'grocery_list_data';

  // Зберегти список
  Future<void> saveItems(List<GroceryItem> items) async {
    final prefs = await SharedPreferences.getInstance();
    // Перетворюємо список об'єктів у список рядків JSON
    final String encodedData = json.encode(
      items.map((item) => item.toMap()).toList(),
    );
    await prefs.setString(_key, encodedData);
  }

  // Завантажити список
  Future<List<GroceryItem>> loadItems() async {
    final prefs = await SharedPreferences.getInstance();
    final String? encodedData = prefs.getString(_key);

    if (encodedData == null) {
      return []; // Якщо даних немає, повертаємо пустий список
    }

    // Розкодовуємо JSON назад у список об'єктів
    final List<dynamic> decodedList = json.decode(encodedData);
    return decodedList.map((item) => GroceryItem.fromMap(item)).toList();
  }
}