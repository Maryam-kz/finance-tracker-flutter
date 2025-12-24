import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../providers/category_provider.dart';
import '../models/category.dart';
import 'add_category_screen.dart';

class CategoriesScreen extends StatefulWidget {
  const CategoriesScreen({Key? key}) : super(key: key);

  @override
  State<CategoriesScreen> createState() => _CategoriesScreenState();
}

class _CategoriesScreenState extends State<CategoriesScreen>
    with SingleTickerProviderStateMixin {
  late TabController _tabController;
  String _currentType = 'expense';

  @override
  void initState() {
    super.initState();

    _tabController = TabController(length: 2, vsync: this);

    // Load categories whenever tab changes
    _tabController.addListener(() {
      if (_tabController.indexIsChanging) return; // only when fully switched
      setState(() {
        _currentType = _tabController.index == 0 ? 'expense' : 'income';
      });
      Provider.of<CategoryProvider>(context, listen: false)
          .loadCategories(_currentType);
    });
  }

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    // Load categories for initial tab
    Provider.of<CategoryProvider>(context, listen: false)
        .loadCategories(_currentType);
  }

  @override
  Widget build(BuildContext context) {
    final provider = Provider.of<CategoryProvider>(context);

    return Scaffold(
      appBar: AppBar(
        title: const Text("Categories"),
        bottom: TabBar(
          controller: _tabController,
          tabs: const [
            Tab(text: "Expense"),
            Tab(text: "Income"),
          ],
        ),
      ),
      floatingActionButton: FloatingActionButton(
        child: const Icon(Icons.add),
        onPressed: () {
          // Navigate to full-page AddCategoryScreen
          Navigator.push(
            context,
            MaterialPageRoute(builder: (_) => const AddCategoryScreen()),
          );
        },
      ),
      body: provider.categories.isEmpty
          ? Center(
        child: Text(
          "No categories found",
          style: TextStyle(fontSize: 16, color: Colors.grey[600]),
        ),
      )
          : ListView.builder(
        itemCount: provider.categories.length,
        itemBuilder: (_, i) {
          final cat = provider.categories[i];
          return ListTile(
            leading:
            Icon(IconData(cat.iconCode, fontFamily: 'MaterialIcons')),
            title: Text(cat.name),
            trailing: IconButton(
              icon: const Icon(Icons.delete, color: Colors.red),
              onPressed: () async {
                await provider.deleteCategory(cat.id!, _currentType);
              },
            ),
          );
        },
      ),
    );
  }
}
