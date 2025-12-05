import 'package:flutter/material.dart';
import '../models/grocery_item.dart';
import '../widgets/grocery_list_title.dart';
import '../widgets/add_item_dialog.dart';
import '../widgets/category_menu.dart';
import '../services/storage_service.dart'; 
import '../data/data.dart'; 

class HomeScreen extends StatefulWidget {
  const HomeScreen({super.key});

  @override
  State<HomeScreen> createState() => _HomeScreenState();
}

class _HomeScreenState extends State<HomeScreen> {
  List<GroceryItem> _items = [];
  final StorageService _storageService = StorageService(); // Екземпляр сервісу
  
  GroceryCategory _selectedCategoryFilter = GroceryCategory.all;
  String _sortCriteria = 'date';
  bool _isLoading = true; // Індикатор завантаження

  @override
  void initState() {
    super.initState();
    _loadData();
  }

  // Завантаження даних
  Future<void> _loadData() async {
    try {
      final loadedItems = await _storageService.loadItems();
      
      setState(() {
        if (loadedItems.isEmpty) {
          // Якщо пам'ять пуста, завантажуємо тестові приклади
          _items = getExampleItems();
          // І одразу зберігаємо їх, щоб наступного разу вони вже були в пам'яті
          _storageService.saveItems(_items);
        } else {
          _items = loadedItems;
        }
        _isLoading = false;
      });
    } catch (e) {
      // Обробка помилок (наприклад, якщо формат JSON змінився)
      setState(() => _isLoading = false);
      print("Error loading data: $e");
    }
  }

  // Метод для збереження (викликаємо його після будь-якої зміни списку)
  void _saveData() {
    _storageService.saveItems(_items);
  }

  void _addItem(String name, int quantity, GroceryCategory category) {
    setState(() {
      _items.add(GroceryItem(
        id: DateTime.now().toString(),
        name: name,
        quantity: quantity,
        category: category,
        createdAt: DateTime.now(),
      ));
      _saveData(); // <--- Зберігаємо
    });
  }

  void _deleteItem(String id) {
    setState(() {
      _items.removeWhere((item) => item.id == id);
      _saveData(); // <--- Зберігаємо
    });
  }

  void _toggleStatus(String id) {
    setState(() {
      final index = _items.indexWhere((item) => item.id == id);
      if (index != -1) {
        _items[index].isBought = !_items[index].isBought;
        _saveData(); // <--- Зберігаємо
      }
    });
  }

  // ... (Решта коду get _filteredAndSortedItems та build залишається майже без змін)

  @override
  Widget build(BuildContext context) {
    // Якщо дані ще вантажаться, показуємо спіннер
    if (_isLoading) {
      return const Scaffold(
        body: Center(child: CircularProgressIndicator()),
      );
    }
    
    // ... Ваш попередній код build
    // (Не забудьте додати import '../widgets/category_menu.dart';)
    final displayList = _filteredAndSortedItems;
    
    return Scaffold(
      appBar: AppBar(
        title: const Text('Мій Кошик'),
        actions: [
            // Ваше меню сортування
             PopupMenuButton<String>(
            onSelected: (value) => setState(() => _sortCriteria = value),
            itemBuilder: (context) => [
              const PopupMenuItem(value: 'date', child: Text('Сортувати: Спочатку нові')),
              const PopupMenuItem(value: 'alpha', child: Text('Сортувати: А-Я')),
              const PopupMenuItem(value: 'active', child: Text('Фільтр: Тільки не куплені')),
            ],
            icon: const Icon(Icons.sort),
          ),
        ],
      ),
      body: Column(
        children: [
           const SizedBox(height: 10),
           CategoryMenu(
            selectedCategory: _selectedCategoryFilter,
            onCategorySelected: (category) {
              setState(() {
                _selectedCategoryFilter = category;
              });
            },
          ),
          const SizedBox(height: 10),
          Expanded(
            child: displayList.isEmpty
                ? const Center(child: Text("Список порожній"))
                : ListView.builder(
                    itemCount: displayList.length,
                    itemBuilder: (context, index) {
                      final item = displayList[index];
                      return GroceryListTile(
                        item: item,
                        onToggle: () => _toggleStatus(item.id),
                        onDelete: () => _deleteItem(item.id),
                      );
                    },
                  ),
          ),
        ],
      ),
      floatingActionButton: FloatingActionButton.extended(
        onPressed: _showAddDialog, 
        label: const Text('Товар'),
        icon: const Icon(Icons.add),
      ),
    );
  }

   List<GroceryItem> get _filteredAndSortedItems {
    List<GroceryItem> list;
    if (_selectedCategoryFilter == GroceryCategory.all) {
      list = List.from(_items);
    } else {
      list = _items.where((item) => item.category == _selectedCategoryFilter).toList();
    }

    if (_sortCriteria == 'alpha') {
      list.sort((a, b) => a.name.compareTo(b.name));
    } else if (_sortCriteria == 'active') {
      list = list.where((item) => !item.isBought).toList();
    } else {
      list.sort((a, b) => b.createdAt.compareTo(a.createdAt));
    }
    
    list.sort((a, b) {
      if (a.isBought && !b.isBought) return 1;
      if (!a.isBought && b.isBought) return -1;
      return 0;
    });

    return list;
  }

  void _showAddDialog() {
    showDialog(
      context: context,
      builder: (context) => AddItemDialog(onAdd: _addItem),
    );
  }
}