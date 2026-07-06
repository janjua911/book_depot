import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../../providers/category_provider.dart';
import '../../utils/helpers.dart';
import '../../widgets/custom_button.dart';
import '../../widgets/custom_text_field.dart';
import '../../models/category_model.dart'; 
import '../../utils/helpers.dart';
import '../../utils/validators.dart'; 

class AdminCategoriesScreen extends StatefulWidget {
  const AdminCategoriesScreen({super.key});

  @override
  State<AdminCategoriesScreen> createState() => _AdminCategoriesScreenState();
}

class _AdminCategoriesScreenState extends State<AdminCategoriesScreen> {
  @override
  void initState() {
    super.initState();
    context.read<CategoryProvider>().fetchCategories();
  }

  @override
  Widget build(BuildContext context) {
    final categoryProvider = context.watch<CategoryProvider>();

    return Scaffold(
      appBar: AppBar(
        title: const Text('Manage Categories'),
        actions: [
          IconButton(
            icon: const Icon(Icons.add),
            onPressed: () => _showAddCategoryDialog(context),
          ),
        ],
      ),
      body: ListView.builder(
        padding: const EdgeInsets.all(16),
        itemCount: categoryProvider.categories.length,
        itemBuilder: (context, index) {
          final category = categoryProvider.categories[index];
          return Card(
            margin: const EdgeInsets.only(bottom: 12),
            child: ListTile(
              leading: CircleAvatar(
                backgroundColor: Colors.blue.withOpacity(0.1),
                child: const Icon(Icons.category, color: Colors.blue),
              ),
              title: Text(category.name, style: const TextStyle(fontWeight: FontWeight.w600)),
              subtitle: Text('${category.productCount} products'),
              trailing: Row(
                mainAxisSize: MainAxisSize.min,
                children: [
                  IconButton(
                    icon: const Icon(Icons.edit, color: Colors.blue),
                    onPressed: () => _showEditCategoryDialog(context, category),
                  ),
                  IconButton(
                    icon: const Icon(Icons.delete, color: Colors.red),
                    onPressed: () => _deleteCategory(context, category.id),
                  ),
                ],
              ),
            ),
          );
        },
      ),
    );
  }

  void _showAddCategoryDialog(BuildContext context) {
    final controller = TextEditingController();
    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('Add Category'),
        content: CustomTextField(
          label: 'Category Name',
          controller: controller,
          validator: (v) => Validators.validateRequired(v, 'Name'),
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context),
            child: const Text('Cancel'),
          ),
          ElevatedButton(
            onPressed: () async {
              if (controller.text.isEmpty) return;
              final now = DateTime.now();
              final success = await context.read<CategoryProvider>().addCategory(
                    CategoryModel(
                      id: DateTime.now().millisecondsSinceEpoch.toString(),
                      name: controller.text,
                      createdAt: now,
                      updatedAt: now,
                    ),
                  );
              if (mounted) {
                Navigator.pop(context);
                Helpers.showSnackBar(
                  context,
                  success ? 'Category added!' : 'Failed to add category',
                  isError: !success,
                );
              }
            },
            child: const Text('Add'),
          ),
        ],
      ),
    );
  }

  void _showEditCategoryDialog(BuildContext context, CategoryModel category) {
    final controller = TextEditingController(text: category.name);
    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('Edit Category'),
        content: CustomTextField(
          label: 'Category Name',
          controller: controller,
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context),
            child: const Text('Cancel'),
          ),
          ElevatedButton(
            onPressed: () async {
              final success = await context.read<CategoryProvider>().updateCategory(
                    category.copyWith(name: controller.text),
                  );
              if (mounted) {
                Navigator.pop(context);
                Helpers.showSnackBar(
                  context,
                  success ? 'Category updated!' : 'Failed to update',
                  isError: !success,
                );
              }
            },
            child: const Text('Update'),
          ),
        ],
      ),
    );
  }

  Future<void> _deleteCategory(BuildContext context, String categoryId) async {
    final confirm = await Helpers.showConfirmDialog(
      context,
      title: 'Delete Category',
      message: 'Are you sure? This cannot be undone.',
      isDanger: true,
    );
    if (confirm) {
      final success = await context.read<CategoryProvider>().deleteCategory(categoryId);
      if (mounted) {
        Helpers.showSnackBar(
          context,
          success ? 'Category deleted!' : 'Failed to delete',
          isError: !success,
        );
      }
    }
  }
}