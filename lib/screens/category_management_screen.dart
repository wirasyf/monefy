import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../providers/transaction_provider.dart';
import '../theme/neubrutalism_theme.dart';
import '../widgets/neu_card.dart';
import '../utils/translations.dart';

class CategoryManagementScreen extends StatefulWidget {
  const CategoryManagementScreen({super.key});

  @override
  State<CategoryManagementScreen> createState() => _CategoryManagementScreenState();
}

class _CategoryManagementScreenState extends State<CategoryManagementScreen> {
  String _selectedType = 'Expense';

  @override
  Widget build(BuildContext context) {
    final theme = NeuTheme.of(context);
    final provider = Provider.of<TransactionProvider>(context);

    return Scaffold(
      appBar: AppBar(
        title: Text('Manage Categories'.tr(context)),
        bottom: PreferredSize(
          preferredSize: const Size.fromHeight(3),
          child: Container(color: theme.border, height: 3),
        ),
      ),
      body: Column(
        children: [
          // Toggle Type
          Padding(
            padding: const EdgeInsets.all(16.0),
            child: Row(
              children: [
                Expanded(
                  child: GestureDetector(
                    onTap: () => setState(() => _selectedType = 'Income'),
                    child: AnimatedContainer(
                      duration: const Duration(milliseconds: 150),
                      padding: const EdgeInsets.symmetric(vertical: 12),
                      decoration: NeuTheme.neuDecoration(context, 
                        color: _selectedType == 'Income' ? theme.primary : theme.surface,
                        offset: _selectedType == 'Income' ? const Offset(2, 2) : NeuTheme.shadowOffset,
                      ),
                      child: Center(
                        child: Text(
                          'Income'.tr(context),
                          style: TextStyle(
                            fontWeight: FontWeight.w900,
                            color: _selectedType == 'Income' ? Colors.white : theme.text,
                          ),
                        ),
                      ),
                    ),
                  ),
                ),
                const SizedBox(width: 12),
                Expanded(
                  child: GestureDetector(
                    onTap: () => setState(() => _selectedType = 'Expense'),
                    child: AnimatedContainer(
                      duration: const Duration(milliseconds: 150),
                      padding: const EdgeInsets.symmetric(vertical: 12),
                      decoration: NeuTheme.neuDecoration(context, 
                        color: _selectedType == 'Expense' ? theme.accent : theme.surface,
                        offset: _selectedType == 'Expense' ? const Offset(2, 2) : NeuTheme.shadowOffset,
                      ),
                      child: Center(
                        child: Text(
                          'Expense'.tr(context),
                          style: TextStyle(
                            fontWeight: FontWeight.w900,
                            color: _selectedType == 'Expense' ? Colors.white : theme.text,
                          ),
                        ),
                      ),
                    ),
                  ),
                ),
              ],
            ),
          ),
          
          Expanded(
            child: FutureBuilder<List<String>>(
              future: provider.getCategories(_selectedType),
              builder: (context, snapshot) {
                if (snapshot.connectionState == ConnectionState.waiting) {
                  return const Center(child: CircularProgressIndicator());
                }
                if (snapshot.hasError || !snapshot.hasData || snapshot.data!.isEmpty) {
                  return Center(child: Text('No categories found.'.tr(context), style: const TextStyle(fontWeight: FontWeight.bold)));
                }
                final cats = snapshot.data!;
                return ListView.builder(
                  padding: const EdgeInsets.all(16),
                  itemCount: cats.length,
                  itemBuilder: (context, index) {
                    final cat = cats[index];
                    return Padding(
                      padding: const EdgeInsets.only(bottom: 12),
                      child: NeuCard(
                        color: theme.surface,
                        padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
                        child: Row(
                          mainAxisAlignment: MainAxisAlignment.spaceBetween,
                          children: [
                            Text(cat.tr(context), style: const TextStyle(fontWeight: FontWeight.w800, fontSize: 16)),
                            IconButton(
                              icon: const Icon(Icons.delete_outline, color: Colors.red),
                              onPressed: () => _deleteCategory(context, cat, _selectedType),
                            ),
                          ],
                        ),
                      ),
                    );
                  },
                );
              },
            ),
          ),
        ],
      ),
      floatingActionButton: FloatingActionButton(
        backgroundColor: theme.primary,
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(0),
          side: BorderSide(width: 3, color: theme.text),
        ),
        onPressed: () => _showAddCategoryDialog(context),
        child: Icon(Icons.add, color: theme.text),
      ),
    );
  }

  Future<void> _deleteCategory(BuildContext context, String name, String type) async {
    final theme = NeuTheme.of(context);
    final confirm = await showDialog<bool>(
      context: context,
      builder: (ctx) => AlertDialog(
        shape: RoundedRectangleBorder(
          side: BorderSide(color: theme.border, width: 3),
          borderRadius: BorderRadius.circular(0),
        ),
        title: Text('Delete Category?'.tr(context), style: const TextStyle(fontWeight: FontWeight.w900)),
        content: Text('Are you sure you want to delete "%s"?'.tr(context).replaceAll('%s', name)),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(ctx, false),
            child: Text('Cancel'.tr(context), style: const TextStyle(fontWeight: FontWeight.bold)),
          ),
          TextButton(
            onPressed: () => Navigator.pop(ctx, true),
            child: Text('Delete'.tr(context), style: const TextStyle(fontWeight: FontWeight.bold, color: Colors.red)),
          ),
        ],
      ),
    );

    if (confirm == true) {
      if (!context.mounted) return;
      final provider = Provider.of<TransactionProvider>(context, listen: false);
      await provider.deleteCategory(name, type);
      setState(() {}); // refresh FutureBuilder
    }
  }

  Future<void> _showAddCategoryDialog(BuildContext context) async {
    final theme = NeuTheme.of(context);
    final controller = TextEditingController();
    final result = await showDialog<String>(
      context: context,
      builder: (ctx) => AlertDialog(
        shape: RoundedRectangleBorder(
          side: BorderSide(color: theme.border, width: 3),
          borderRadius: BorderRadius.circular(0),
        ),
        title: Text('Add Category'.tr(context), style: const TextStyle(fontWeight: FontWeight.w900)),
        content: Container(
          decoration: NeuTheme.neuDecoration(context, color: theme.surface),
          child: TextField(
            controller: controller,
            autofocus: true,
            style: TextStyle(fontWeight: FontWeight.w600, color: theme.text),
            decoration: InputDecoration(
              hintText: 'Category Name'.tr(context),
              border: InputBorder.none,
              contentPadding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
            ),
          ),
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(ctx),
            child: Text('Cancel'.tr(context), style: TextStyle(fontWeight: FontWeight.bold, color: theme.text)),
          ),
          TextButton(
            onPressed: () {
              if (controller.text.trim().isNotEmpty) {
                Navigator.pop(ctx, controller.text.trim());
              }
            },
            child: Text('Add'.tr(context), style: TextStyle(fontWeight: FontWeight.bold, color: theme.text)),
          ),
        ],
      ),
    );

    if (result != null) {
      if (!context.mounted) return;
      final provider = Provider.of<TransactionProvider>(context, listen: false);
      await provider.addCategory(result, _selectedType);
      setState(() {}); // refresh FutureBuilder
    }
  }
}
