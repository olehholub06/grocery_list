import 'package:flutter/material.dart';
import '../models/grocery_item.dart';
import '../widgets/grocery_list_title.dart';
import '../widgets/add_item_dialog.dart';
import '../widgets/category_menu.dart';
import '../services/storage_service.dart';
import '../data/data.dart';
import '../services/notification_service.dart';

class HomeScreen extends StatefulWidget {
  const HomeScreen({super.key});

  @override
  State<HomeScreen> createState() => _HomeScreenState();
}

class _HomeScreenState extends State<HomeScreen> with WidgetsBindingObserver {
  List<GroceryItem> _items = [];
  final StorageService _storageService = StorageService();
  
  GroceryCategory _selectedCategoryFilter = GroceryCategory.all;
  String _sortCriteria = 'date';
  bool _isLoading = true;

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addObserver(this);
    _initNotifications();
    _loadData();
  }

  @override
  void dispose() {
    WidgetsBinding.instance.removeObserver(this);
    super.dispose();
  }

  Future<void> _initNotifications() async {
    await NotificationService.init();
    await NotificationService.showNotification(
      title: 'Вітаємо!', 
      body: 'Ваш список покупок готовий до роботи 🛒'
    );
  }

  @override
  void didChangeAppLifecycleState(AppLifecycleState state) {
    super.didChangeAppLifecycleState(state);
    if (state == AppLifecycleState.paused) {
      NotificationService.showNotification(
        title: 'Не забудьте купити!', 
        body: 'Повертайтеся до списку, коли будете в магазині.'
      );
    }
  }

  Future<void> _loadData() async {
    try {
      final loadedItems = await _storageService.loadItems();
      setState(() {
        if (loadedItems.isEmpty) {
          _items = getExampleItems();
          _storageService.saveItems(_items);
        } else {
          _items = loadedItems;
        }
        _isLoading = false;
      });
    } catch (e) {
      setState(() => _isLoading = false);
      print("Error loading data: $e");
    }
  }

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
      _saveData();
    });
  }

  void _deleteItem(String id) {
    setState(() {
      _items.removeWhere((item) => item.id == id);
      _saveData();
    });
  }

  void _toggleStatus(String id) {
    setState(() {
      final index = _items.indexWhere((item) => item.id == id);
      if (index != -1) {
        _items[index].isBought = !_items[index].isBought;
        _saveData();
      }
    });
  }

  void _showAddDialog() {
    showDialog(
      context: context,
      builder: (context) => AddItemDialog(onAdd: _addItem),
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

  @override
  Widget build(BuildContext context) {
    if (_isLoading) {
      return const Scaffold(
        body: Center(child: CircularProgressIndicator()),
      );
    }
    
    final displayList = _filteredAndSortedItems;
    
    return Scaffold(
      appBar: AppBar(
        title: const Text('Мій Кошик'),
        actions: [
          // --- НОВА КНОПКА СПОВІЩЕНЬ ---
          IconButton(
            icon: const Icon(Icons.notifications_active),
            tooltip: 'Надіслати тест',
            onPressed: () async {
              await NotificationService.showNotification(
                title: 'Перевірка зв\'язку 🔔', 
                body: 'Це ручне сповіщення, викликане кнопкою.'
              );
            },
          ),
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
}