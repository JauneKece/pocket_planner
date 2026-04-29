import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:uuid/uuid.dart';
import '../bloc/category_bloc.dart';
import '../widgets/category_card.dart';
import '../widgets/add_edit_category_dialog.dart';
import '../../domain/entities/category.dart';

class CategoryManagementScreen extends StatelessWidget {
  const CategoryManagementScreen({Key? key}) : super(key: key);

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('Manage Categories'), centerTitle: true),
      body: BlocBuilder<CategoryBloc, CategoryState>(
        builder: (context, state) {
          if (state is CategoryLoadingState) {
            return const Center(child: CircularProgressIndicator());
          } else if (state is CategoryLoadedState) {
            return state.categories.isEmpty
                ? _buildEmptyState(context)
                : _buildCategoryList(context, state.categories);
          } else if (state is CategoryErrorState) {
            return Center(
              child: Column(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  const Icon(Icons.error, size: 48, color: Colors.red),
                  const SizedBox(height: 16),
                  Text(state.message),
                  const SizedBox(height: 16),
                  ElevatedButton(
                    onPressed: () {
                      context.read<CategoryBloc>().add(
                        const LoadCategoriesEvent(),
                      );
                    },
                    child: const Text('Retry'),
                  ),
                ],
              ),
            );
          }

          return const Center(child: Text('No data'));
        },
      ),
      floatingActionButton: FloatingActionButton(
        onPressed: () => _showCategoryDialog(context),
        tooltip: 'Add Category',
        child: const Icon(Icons.add),
      ),
    );
  }

  Widget _buildEmptyState(BuildContext context) {
    return Center(
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          const Icon(Icons.folder_open, size: 64, color: Colors.grey),
          const SizedBox(height: 16),
          const Text('No categories yet'),
          const SizedBox(height: 16),
          ElevatedButton.icon(
            onPressed: () => _showCategoryDialog(context),
            icon: const Icon(Icons.add),
            label: const Text('Create First Category'),
          ),
        ],
      ),
    );
  }

  Widget _buildCategoryList(BuildContext context, List<Category> categories) {
    return ListView.builder(
      padding: const EdgeInsets.all(8),
      itemCount: categories.length,
      itemBuilder: (context, index) {
        final category = categories[index];
        return CategoryCard(
          category: category,
          onEdit: () => _showCategoryDialog(context, category),
          onDelete: () => _showDeleteDialog(context, category),
        );
      },
    );
  }

  void _showCategoryDialog(BuildContext context, [Category? category]) async {
    final result = await showDialog<Category>(
      context: context,
      builder: (context) => AddEditCategoryDialog(category: category),
    );

    if (result != null) {
      if (category != null) {
        // Update existing category
        if (!context.mounted) return;
        context.read<CategoryBloc>().add(UpdateCategoryEvent(result));
      } else {
        // Create new category with UUID
        final newCategory = Category(
          id: const Uuid().v4(),
          name: result.name,
          color: result.color,
          icon: result.icon,
          createdAt: DateTime.now(),
        );
        if (!context.mounted) return;
        context.read<CategoryBloc>().add(CreateCategoryEvent(newCategory));
      }
    }
  }

  void _showDeleteDialog(BuildContext context, Category category) {
    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('Delete Category?'),
        content: Text(
          'Are you sure you want to delete "${category.name}"? This action cannot be undone.',
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context),
            child: const Text('Cancel'),
          ),
          ElevatedButton(
            onPressed: () {
              context.read<CategoryBloc>().add(
                DeleteCategoryEvent(category.id),
              );
              Navigator.pop(context);
            },
            style: ElevatedButton.styleFrom(backgroundColor: Colors.red),
            child: const Text('Delete'),
          ),
        ],
      ),
    );
  }
}
