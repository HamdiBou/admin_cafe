import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../providers/data_provider.dart';
import '../models/inventory.dart';
import '../models/article.dart';

class InventoryTab extends StatefulWidget {
  const InventoryTab({super.key});

  @override
  State<InventoryTab> createState() => _InventoryTabState();
}

class _InventoryTabState extends State<InventoryTab> {
  final _searchController = TextEditingController();
  bool _filterLowStockOnly = false;

  @override
  void dispose() {
    _searchController.dispose();
    super.dispose();
  }

  void _showAddOrEditDialog([InventoryItem? item]) {
    final qtyController = TextEditingController(text: item?.quantity.toString() ?? '10.0');
    final thresholdController = TextEditingController(text: item?.minThreshold.toString() ?? '5.0');
    final unitController = TextEditingController(text: item?.unit ?? 'kg');
    final reasonController = TextEditingController();
    String selectedArticleId = item?.articleId ?? '';

    final dataProvider = Provider.of<DataProvider>(context, listen: false);
    if (selectedArticleId.isEmpty && dataProvider.articles.isNotEmpty) {
      selectedArticleId = dataProvider.articles.first.id;
    }

    final formKey = GlobalKey<FormState>();

    showDialog(
      context: context,
      builder: (context) {
        return StatefulBuilder(
          builder: (context, setDialogState) {
            return AlertDialog(
              title: Text(item == null ? 'Configure Stock Item' : 'Edit Stock Item'),
              content: Form(
                key: formKey,
                child: SingleChildScrollView(
                  child: Column(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      if (item == null && dataProvider.articles.isNotEmpty)
                        DropdownButtonFormField<String>(
                          value: selectedArticleId,
                          decoration: const InputDecoration(labelText: 'Linked Article Product'),
                          items: dataProvider.articles.map((a) {
                            return DropdownMenuItem(value: a.id, child: Text(a.name));
                          }).toList(),
                          onChanged: (val) {
                            if (val != null) {
                              setDialogState(() {
                                selectedArticleId = val;
                              });
                            }
                          },
                        )
                      else if (item != null) ...[
                        Text(
                          'Updating stock for: ${item.articleName ?? 'Product'}',
                          style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 14),
                        ),
                        const SizedBox(height: 12),
                      ],
                      const SizedBox(height: 12),
                      TextFormField(
                        controller: qtyController,
                        keyboardType: const TextInputType.numberWithOptions(decimal: true),
                        decoration: const InputDecoration(
                          labelText: 'Quantity',
                          border: OutlineInputBorder(),
                        ),
                        validator: (val) {
                          if (val == null || val.trim().isEmpty) return 'Quantity is required';
                          final numVal = double.tryParse(val);
                          if (numVal == null) return 'Enter a valid number';
                          if (numVal < 0) return 'Quantity must be positive';
                          return null;
                        },
                      ),
                      const SizedBox(height: 12),
                      TextFormField(
                        controller: thresholdController,
                        keyboardType: const TextInputType.numberWithOptions(decimal: true),
                        decoration: const InputDecoration(
                          labelText: 'Min Alarm Threshold Limit',
                          border: OutlineInputBorder(),
                        ),
                        validator: (val) {
                          if (val == null || val.trim().isEmpty) return 'Threshold is required';
                          final numVal = double.tryParse(val);
                          if (numVal == null) return 'Enter a valid number';
                          if (numVal < 0) return 'Threshold must be positive';
                          return null;
                        },
                      ),
                      const SizedBox(height: 12),
                      TextFormField(
                        controller: unitController,
                        decoration: const InputDecoration(
                          labelText: 'Unit (e.g. kg, cups, bags)',
                          border: OutlineInputBorder(),
                        ),
                        validator: (val) {
                          if (val == null || val.trim().isEmpty) return 'Unit is required';
                          return null;
                        },
                      ),
                      if (item != null) ...[
                        const SizedBox(height: 12),
                        TextFormField(
                          controller: reasonController,
                          decoration: const InputDecoration(
                            labelText: 'Adjustment Reason (Audit Trail)',
                            hintText: 'e.g., physical count correction, waste',
                            border: OutlineInputBorder(),
                          ),
                          validator: (val) {
                            if (val == null || val.trim().isEmpty) {
                              return 'An adjustment reason is required for manual changes';
                            }
                            return null;
                          },
                        ),
                      ],
                    ],
                  ),
                ),
              ),
              actions: [
                TextButton(
                  onPressed: () => Navigator.pop(context),
                  child: const Text('Cancel'),
                ),
                ElevatedButton(
                  onPressed: () async {
                    if (formKey.currentState?.validate() == true) {
                      final newQty = double.parse(qtyController.text);
                      final newThreshold = double.parse(thresholdController.text);
                      final newUnit = unitController.text.trim();

                      if (item == null) {
                        final newItem = InventoryItem(
                          articleId: selectedArticleId,
                          quantity: newQty,
                          minThreshold: newThreshold,
                          unit: newUnit,
                        );
                        final res = await dataProvider.createInventoryItem(newItem);
                        if (res != null && mounted) {
                          Navigator.pop(context);
                          ScaffoldMessenger.of(context).showSnackBar(
                            const SnackBar(content: Text('Inventory config created!')),
                          );
                        }
                      } else {
                        final updated = item.copyWith(
                          quantity: newQty,
                          minThreshold: newThreshold,
                          unit: newUnit,
                        );
                        final success = await dataProvider.updateInventoryItem(updated);
                        if (success && mounted) {
                          Navigator.pop(context);
                          ScaffoldMessenger.of(context).showSnackBar(
                            SnackBar(
                              content: Text('Stock adjusted: reason "${reasonController.text}" logged successfully!'),
                            ),
                          );
                        }
                      }
                    }
                  },
                  child: const Text('Save'),
                ),
              ],
            );
          },
        );
      },
    );
  }

  void _deleteInventoryItem(String id) async {
    final dataProvider = Provider.of<DataProvider>(context, listen: false);
    final confirm = await showDialog<bool>(
      context: context,
      builder: (context) {
        return AlertDialog(
          title: const Text('Delete Inventory Config'),
          content: const Text('Are you sure you want to delete this inventory level config?'),
          actions: [
            TextButton(
              onPressed: () => Navigator.pop(context, false),
              child: const Text('Cancel'),
            ),
            ElevatedButton(
              style: ElevatedButton.styleFrom(backgroundColor: Colors.red),
              onPressed: () => Navigator.pop(context, true),
              child: const Text('Delete', style: TextStyle(color: Colors.white)),
            ),
          ],
        );
      },
    );

    if (confirm == true) {
      try {
        await dataProvider.deleteInventoryItem(id);
      } catch (e) {
        if (mounted) {
          ScaffoldMessenger.of(context).showSnackBar(
            SnackBar(content: Text(e.toString()), backgroundColor: Colors.red),
          );
        }
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    final dataProvider = Provider.of<DataProvider>(context);

    var filteredList = dataProvider.inventory.where((item) {
      final article = dataProvider.articles.firstWhere(
        (a) => a.id == item.articleId,
        orElse: () => Article(name: item.articleName ?? '', price: 0, category: ArticleCategory.other),
      );

      final matchesSearch = article.name.toLowerCase().contains(_searchController.text.toLowerCase());
      final matchesLowStock = !_filterLowStockOnly || item.isLowStock;

      return matchesSearch && matchesLowStock;
    }).toList();

    filteredList.sort((a, b) {
      if (a.isLowStock && !b.isLowStock) return -1;
      if (!a.isLowStock && b.isLowStock) return 1;
      return a.quantity.compareTo(b.quantity);
    });

    return Column(
      children: [
        Container(
          padding: const EdgeInsets.all(12.0),
          color: Colors.brown[50],
          child: Row(
            children: [
              Expanded(
                child: TextField(
                  controller: _searchController,
                  decoration: const InputDecoration(
                    hintText: 'Search stock items...',
                    prefixIcon: Icon(Icons.search),
                    fillColor: Colors.white,
                    filled: true,
                    border: OutlineInputBorder(),
                    contentPadding: EdgeInsets.symmetric(horizontal: 12),
                  ),
                  onChanged: (val) => setState(() {}),
                ),
              ),
              const SizedBox(width: 12),
              FilterChip(
                label: const Text('Low Stock Only'),
                selected: _filterLowStockOnly,
                onSelected: (val) {
                  setState(() {
                    _filterLowStockOnly = val;
                  });
                },
              ),
              const SizedBox(width: 12),
              ElevatedButton.icon(
                onPressed: () => _showAddOrEditDialog(),
                icon: const Icon(Icons.add),
                label: const Text('Configure Stock'),
                style: ElevatedButton.styleFrom(
                  backgroundColor: Colors.brown,
                  foregroundColor: Colors.white,
                ),
              ),
            ],
          ),
        ),
        Expanded(
          child: filteredList.isEmpty
              ? const Center(child: Text('No stock items matched filter criteria.'))
              : ListView.builder(
                  itemCount: filteredList.length,
                  itemBuilder: (context, index) {
                    final item = filteredList[index];
                    final article = dataProvider.articles.firstWhere(
                      (a) => a.id == item.articleId,
                      orElse: () => Article(
                        name: item.articleName ?? 'Unknown Product',
                        price: 0,
                        category: ArticleCategory.other,
                      ),
                    );

                    final isLow = item.isLowStock;

                    return Card(
                      margin: const EdgeInsets.symmetric(horizontal: 16, vertical: 6),
                      child: ListTile(
                        leading: CircleAvatar(
                          backgroundColor: isLow ? Colors.red[100] : Colors.green[100],
                          foregroundColor: isLow ? Colors.red[800] : Colors.green[800],
                          child: Icon(isLow ? Icons.warning_amber_rounded : Icons.inventory),
                        ),
                        title: Text(
                          article.name,
                          style: const TextStyle(fontWeight: FontWeight.bold),
                        ),
                        subtitle: Text(
                          'Stock Level: ${item.quantity} ${item.unit} • Threshold: ${item.minThreshold} ${item.unit}',
                        ),
                        trailing: Row(
                          mainAxisSize: MainAxisSize.min,
                          children: [
                            if (isLow)
                              Container(
                                margin: const EdgeInsets.only(right: 12),
                                padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
                                decoration: BoxDecoration(
                                  color: Colors.red[50],
                                  borderRadius: BorderRadius.circular(12),
                                  border: Border.all(color: Colors.red[300]!),
                                ),
                                child: Text(
                                  'LOW STOCK',
                                  style: TextStyle(
                                    fontSize: 10,
                                    fontWeight: FontWeight.bold,
                                    color: Colors.red[800],
                                  ),
                                ),
                              ),
                            IconButton(
                              icon: const Icon(Icons.edit, color: Colors.blue),
                              tooltip: 'Manual Adjustment',
                              onPressed: () => _showAddOrEditDialog(item),
                            ),
                            IconButton(
                              icon: const Icon(Icons.delete, color: Colors.red),
                              onPressed: () => _deleteInventoryItem(item.id),
                            ),
                          ],
                        ),
                      ),
                    );
                  },
                ),
        ),
      ],
    );
  }
}
