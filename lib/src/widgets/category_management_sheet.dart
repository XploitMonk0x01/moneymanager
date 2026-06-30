import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../models/models.dart';
import '../providers/providers.dart';
import '../data/category_data.dart';
import '../data/category_icon_catalog.dart';

// ignore_for_file: library_private_types_in_public_api

class CategoryManagementSheet extends ConsumerStatefulWidget {
  const CategoryManagementSheet({super.key});

  @override
  ConsumerState<CategoryManagementSheet> createState() =>
      _CategoryManagementSheetState();
}

class _CategoryManagementSheetState
    extends ConsumerState<CategoryManagementSheet> {
  final _formKey = GlobalKey<FormState>();
  final _nameController = TextEditingController();
  final _iconSearchController = TextEditingController();
  String _iconSearchQuery = '';
  String _selectedIconKey = CategoryIconCatalog.defaultIcon.key;

  @override
  Widget build(BuildContext context) {
    final categories = ref.watch(categoryListProvider);

    return Container(
      height: MediaQuery.of(context).size.height * 0.8,
      padding: const EdgeInsets.all(16),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            'Manage Categories',
            style: Theme.of(context).textTheme.headlineSmall?.copyWith(
                  fontWeight: FontWeight.bold,
                ),
          ),
          const SizedBox(height: 16),

          // Add new category form
          Card(
            child: Padding(
              padding: const EdgeInsets.all(16),
              child: Form(
                key: _formKey,
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      'Add New Category',
                      style: Theme.of(context).textTheme.titleMedium?.copyWith(
                            fontWeight: FontWeight.bold,
                          ),
                    ),
                    const SizedBox(height: 12),
                    TextFormField(
                      controller: _nameController,
                      decoration: const InputDecoration(
                        labelText: 'Category Name',
                        border: OutlineInputBorder(),
                      ),
                      validator: (value) {
                        if (value == null || value.trim().isEmpty) {
                          return 'Please enter a category name';
                        }
                        return null;
                      },
                    ),
                    const SizedBox(height: 12),
                    Text('Select Icon:',
                        style: Theme.of(context).textTheme.labelLarge),
                    const SizedBox(height: 8),
                    _buildIconPicker(
                      selectedIconKey: _selectedIconKey,
                      searchController: _iconSearchController,
                      searchQuery: _iconSearchQuery,
                      onSearchChanged: (query) =>
                          setState(() => _iconSearchQuery = query),
                      onSelected: (key) =>
                          setState(() => _selectedIconKey = key),
                    ),
                    const SizedBox(height: 16),
                    SizedBox(
                      width: double.infinity,
                      child: FilledButton.icon(
                        onPressed: _addCategory,
                        icon: const Icon(Icons.add),
                        label: const Text('Add Category'),
                      ),
                    ),
                  ],
                ),
              ),
            ),
          ),

          const SizedBox(height: 16),

          // Existing categories
          Text(
            'Existing Categories',
            style: Theme.of(context).textTheme.titleMedium?.copyWith(
                  fontWeight: FontWeight.bold,
                ),
          ),
          const SizedBox(height: 8),

          Expanded(
            child: ListView.builder(
              itemCount: categories.length,
              itemBuilder: (context, index) {
                final category = categories[index];
                return Card(
                  child: ListTile(
                    leading: _buildCategoryLeading(category),
                    title: Text(category.name),
                    trailing: _buildCategoryActions(category),
                  ),
                );
              },
            ),
          ),
        ],
      ),
    );
  }

  Future<void> _addCategory() async {
    if (_formKey.currentState?.validate() ?? false) {
      final newCategory = Category(
        id: DateTime.now().millisecondsSinceEpoch.toString(),
        name: _nameController.text.trim(),
        icon: CategoryIconCatalog.iconForKey(_selectedIconKey),
        iconKey: _selectedIconKey,
        isCustom: true,
      );

      try {
        // Add to provider
        await ref.read(categoryListProvider.notifier).addCategory(newCategory);

        // Reset form
        _nameController.clear();
        _iconSearchController.clear();
        setState(
          () {
            _iconSearchQuery = '';
            _selectedIconKey = CategoryIconCatalog.defaultIcon.key;
          },
        );

        if (mounted) {
          ScaffoldMessenger.of(context).showSnackBar(
            const SnackBar(content: Text('Category added successfully!')),
          );
        }
      } catch (e) {
        if (mounted) {
          ScaffoldMessenger.of(context).showSnackBar(
            SnackBar(content: Text('Failed to add category: $e')),
          );
        }
      }
    }
  }

  void _editCategory(Category category) {
    final editFormKey = GlobalKey<FormState>();
    final editNameController = TextEditingController(text: category.name);
    final editIconSearchController = TextEditingController();
    var iconSearchQuery = '';
    var selectedIconKey = _resolveCategoryIconKey(category);

    showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      builder: (context) {
        return StatefulBuilder(
          builder: (context, setModalState) {
            return SafeArea(
              child: SingleChildScrollView(
                padding: EdgeInsets.only(
                  bottom: MediaQuery.of(context).viewInsets.bottom + 16,
                  left: 16,
                  right: 16,
                  top: 24,
                ),
                child: Column(
                  mainAxisSize: MainAxisSize.min,
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      'Edit Category',
                      style: Theme.of(context).textTheme.titleLarge,
                    ),
                    const SizedBox(height: 16),
                    Form(
                      key: editFormKey,
                      child: TextFormField(
                        controller: editNameController,
                        decoration: const InputDecoration(
                          labelText: 'Category Name',
                          border: OutlineInputBorder(),
                        ),
                        validator: (value) {
                          if (value == null || value.trim().isEmpty) {
                            return 'Please enter a category name';
                          }
                          return null;
                        },
                      ),
                    ),
                    const SizedBox(height: 16),
                    Text('Select Icon:',
                        style: Theme.of(context).textTheme.labelLarge),
                    const SizedBox(height: 8),
                    _buildIconPicker(
                      selectedIconKey: selectedIconKey,
                      searchController: editIconSearchController,
                      searchQuery: iconSearchQuery,
                      onSearchChanged: (query) =>
                          setModalState(() => iconSearchQuery = query),
                      height: 156,
                      onSelected: (key) =>
                          setModalState(() => selectedIconKey = key),
                    ),
                    const SizedBox(height: 16),
                    Align(
                      alignment: Alignment.centerRight,
                      child: FilledButton.icon(
                        onPressed: () async {
                          if (editFormKey.currentState?.validate() ?? false) {
                            final updated = Category(
                              id: category.id,
                              name: editNameController.text.trim(),
                              icon: CategoryIconCatalog.iconForKey(
                                selectedIconKey,
                              ),
                              iconKey: selectedIconKey,
                              isCustom: true,
                            );

                            try {
                              await ref
                                  .read(categoryListProvider.notifier)
                                  .updateCategory(updated);

                              if (context.mounted) {
                                Navigator.of(context).pop();
                                ScaffoldMessenger.of(context).showSnackBar(
                                  const SnackBar(
                                    content: Text(
                                      'Category updated successfully!',
                                    ),
                                  ),
                                );
                              }
                            } catch (e) {
                              if (context.mounted) {
                                ScaffoldMessenger.of(context).showSnackBar(
                                  SnackBar(
                                    content:
                                        Text('Failed to update category: $e'),
                                  ),
                                );
                              }
                            }
                          }
                        },
                        icon: const Icon(Icons.check),
                        label: const Text('Save'),
                      ),
                    ),
                  ],
                ),
              ),
            );
          },
        );
      },
    ).whenComplete(() {
      editNameController.dispose();
      editIconSearchController.dispose();
    });
  }

  String _resolveCategoryIconKey(Category category) {
    return category.iconKey ??
        CategoryIconCatalog.keyForCategoryId(category.id) ??
        CategoryIconCatalog.keyForIconData(category.icon) ??
        CategoryIconCatalog.defaultIcon.key;
  }

  Widget _buildIconPicker({
    required String selectedIconKey,
    required TextEditingController searchController,
    required String searchQuery,
    required ValueChanged<String> onSearchChanged,
    required ValueChanged<String> onSelected,
    double height = 132,
  }) {
    final colorScheme = Theme.of(context).colorScheme;
    final normalizedQuery = searchQuery.toLowerCase().trim();
    final options = CategoryIconCatalog.options.where((option) {
      if (normalizedQuery.isEmpty) return true;
      return option.label.toLowerCase().contains(normalizedQuery) ||
          option.key.toLowerCase().contains(normalizedQuery);
    }).toList();

    return Column(
      mainAxisSize: MainAxisSize.min,
      children: [
        SearchBar(
          controller: searchController,
          leading: const Icon(Icons.search),
          hintText: 'Search icons',
          onChanged: onSearchChanged,
          trailing: [
            if (searchQuery.isNotEmpty)
              IconButton(
                tooltip: 'Clear search',
                icon: const Icon(Icons.close),
                onPressed: () {
                  searchController.clear();
                  onSearchChanged('');
                },
              ),
          ],
        ),
        const SizedBox(height: 12),
        SizedBox(
          height: height,
          child: options.isEmpty
              ? Center(
                  child: Text(
                    'No icons found',
                    style: Theme.of(context).textTheme.bodyMedium?.copyWith(
                          color: colorScheme.onSurfaceVariant,
                        ),
                  ),
                )
              : GridView.builder(
                  scrollDirection: Axis.horizontal,
                  gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
                    crossAxisCount: 2,
                    mainAxisSpacing: 8,
                    crossAxisSpacing: 8,
                  ),
                  itemCount: options.length,
                  itemBuilder: (context, index) {
                    final option = options[index];
                    final isSelected = option.key == selectedIconKey;

                    return Tooltip(
                      message: option.label,
                      child: Semantics(
                        button: true,
                        selected: isSelected,
                        label: option.label,
                        child: InkWell(
                          onTap: () => onSelected(option.key),
                          borderRadius: BorderRadius.circular(18),
                          child: AnimatedContainer(
                            duration: const Duration(milliseconds: 180),
                            curve: Curves.easeOutCubic,
                            decoration: BoxDecoration(
                              color: isSelected
                                  ? colorScheme.primaryContainer
                                  : colorScheme.surfaceContainerHighest,
                              borderRadius: BorderRadius.circular(
                                isSelected ? 22 : 16,
                              ),
                              border: Border.all(
                                color: isSelected
                                    ? colorScheme.primary
                                    : colorScheme.outline
                                        .withValues(alpha: 0.3),
                                width: isSelected ? 2 : 1,
                              ),
                            ),
                            child: Icon(
                              option.icon,
                              size: isSelected ? 30 : 26,
                              color: isSelected
                                  ? colorScheme.onPrimaryContainer
                                  : colorScheme.onSurface,
                            ),
                          ),
                        ),
                      ),
                    );
                  },
                ),
        ),
      ],
    );
  }

  Widget _buildCategoryLeading(Category category) {
    return IconButton.filledTonal(
      tooltip: category.name,
      onPressed: () => _editCategory(category),
      icon: Icon(
        category.icon,
        color: CategoryData.getColor(category.id),
      ),
    );
  }

  Widget _buildCategoryActions(Category category) {
    return Row(
      mainAxisSize: MainAxisSize.min,
      children: [
        IconButton.filledTonal(
          tooltip: 'Edit category',
          icon: const Icon(Icons.edit),
          onPressed: () => _editCategory(category),
        ),
        const SizedBox(width: 8),
        IconButton.filledTonal(
          tooltip: 'Delete category',
          icon: const Icon(Icons.delete),
          style: IconButton.styleFrom(
            foregroundColor: Theme.of(context).colorScheme.error,
            backgroundColor:
                Theme.of(context).colorScheme.errorContainer.withValues(
                      alpha: 0.45,
                    ),
          ),
          onPressed: () => _deleteCategory(category),
        ),
      ],
    );
  }

  void _deleteCategory(Category category) {
    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('Delete Category'),
        content: Text('Are you sure you want to delete "${category.name}"?'),
        actions: [
          TextButton(
            onPressed: () => Navigator.of(context).pop(),
            child: const Text('Cancel'),
          ),
          FilledButton(
            onPressed: () async {
              try {
                await ref
                    .read(categoryListProvider.notifier)
                    .removeCategory(category.id);
                if (context.mounted) {
                  Navigator.of(context).pop();
                  ScaffoldMessenger.of(context).showSnackBar(
                    SnackBar(
                        content:
                            Text('${category.name} deleted successfully!')),
                  );
                }
              } catch (e) {
                if (context.mounted) {
                  Navigator.of(context).pop();
                  ScaffoldMessenger.of(context).showSnackBar(
                    SnackBar(content: Text('Failed to delete category: $e')),
                  );
                }
              }
            },
            style: FilledButton.styleFrom(
                backgroundColor: Theme.of(context).colorScheme.error),
            child: const Text('Delete'),
          ),
        ],
      ),
    );
  }

  @override
  void dispose() {
    _nameController.dispose();
    _iconSearchController.dispose();
    super.dispose();
  }
}
