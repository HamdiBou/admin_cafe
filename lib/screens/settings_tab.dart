import 'dart:convert';
import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../providers/data_provider.dart';
import '../models/settings_item.dart';
import '../widgets/responsive_layout.dart';

class SettingsTab extends StatefulWidget {
  const SettingsTab({super.key});

  @override
  State<SettingsTab> createState() => _SettingsTabState();
}

class _SettingsTabState extends State<SettingsTab> {
  bool _isLoading = false;

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) {
      _loadSettings();
    });
  }

  Future<void> _loadSettings() async {
    if (!mounted) return;
    setState(() => _isLoading = true);
    try {
      final dataProvider = Provider.of<DataProvider>(context, listen: false);
      await dataProvider.loadSettings();
    } catch (e) {
      debugPrint('Error loading settings: $e');
    } finally {
      if (mounted) {
        setState(() => _isLoading = false);
      }
    }
  }

  void _showEditSettingDialog([SettingsItem? item]) {
    final keyController = TextEditingController(text: item?.key ?? '');
    final valController = TextEditingController(text: item?.value ?? '');
    final formKey = GlobalKey<FormState>();
    final dataProvider = Provider.of<DataProvider>(context, listen: false);

    showDialog(
      context: context,
      builder: (context) {
        return AlertDialog(
          title: Text(item == null ? 'Create Setting' : 'Edit Setting'),
          content: Form(
            key: formKey,
            child: SingleChildScrollView(
              child: Column(
                mainAxisSize: MainAxisSize.min,
                children: [
                  TextFormField(
                    controller: keyController,
                    enabled: item == null,
                    decoration: const InputDecoration(
                      labelText: 'Setting Key',
                      border: OutlineInputBorder(),
                    ),
                    validator: (val) {
                      if (val == null || val.trim().isEmpty) {
                        return 'Key is required';
                      }
                      return null;
                    },
                  ),
                  const SizedBox(height: 12),
                  TextFormField(
                    controller: valController,
                    maxLines: 6,
                    decoration: const InputDecoration(
                      labelText: 'JSON Value',
                      alignLabelWithHint: true,
                      border: OutlineInputBorder(),
                    ),
                    validator: (val) {
                      if (val == null || val.trim().isEmpty) {
                        return 'Value is required';
                      }
                      try {
                        jsonDecode(val);
                      } catch (e) {
                        return 'Invalid JSON: $e';
                      }
                      return null;
                    },
                  ),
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
                  final newItem = SettingsItem(
                    key: keyController.text.trim(),
                    value: valController.text.trim(),
                  );
                  final res = await dataProvider.updateSettingsItem(newItem);
                  if (res != null && mounted) {
                    Navigator.pop(context);
                    _loadSettings();
                    ScaffoldMessenger.of(context).showSnackBar(
                      const SnackBar(content: Text('Setting saved successfully!')),
                    );
                  } else if (mounted) {
                    ScaffoldMessenger.of(context).showSnackBar(
                      const SnackBar(content: Text('Error saving setting')),
                    );
                  }
                }
              },
              child: const Text('Save'),
            ),
          ],
        );
      },
    );
  }

  void _deleteSetting(String key) async {
    final dataProvider = Provider.of<DataProvider>(context, listen: false);
    final confirm = await showDialog<bool>(
      context: context,
      builder: (context) {
        return AlertDialog(
          title: const Text('Delete Setting'),
          content: Text('Are you sure you want to delete setting "$key"?'),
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
      final success = await dataProvider.deleteSettingsItem(key);
      if (success) {
        _loadSettings();
        if (mounted) {
          ScaffoldMessenger.of(context).showSnackBar(
            const SnackBar(content: Text('Setting deleted successfully')),
          );
        }
      } else {
        if (mounted) {
          ScaffoldMessenger.of(context).showSnackBar(
            const SnackBar(content: Text('Error deleting setting')),
          );
        }
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    final dataProvider = Provider.of<DataProvider>(context);
    final settingsList = dataProvider.settings;
    final isCompact = ResponsiveLayout.isCompact(context);

    if (_isLoading) {
      return const Center(child: CircularProgressIndicator());
    }

    return Column(
      children: [
        Container(
          padding: const EdgeInsets.all(12.0),
          color: Colors.brown[50],
          child: isCompact
              ? Column(
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  children: [
                    const Text(
                      'Global App & POS JSONB Settings Editor',
                      style: TextStyle(fontWeight: FontWeight.bold, color: Colors.brown, fontSize: 16),
                    ),
                    const SizedBox(height: 12),
                    ElevatedButton.icon(
                      onPressed: () => _showEditSettingDialog(),
                      icon: const Icon(Icons.add),
                      label: const Text('Create Setting'),
                      style: ElevatedButton.styleFrom(
                        backgroundColor: Colors.brown,
                        foregroundColor: Colors.white,
                      ),
                    ),
                  ],
                )
              : Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    const Expanded(
                      child: Text(
                        'Global App & POS JSONB Settings Editor',
                        style: TextStyle(fontWeight: FontWeight.bold, color: Colors.brown, fontSize: 16),
                      ),
                    ),
                    ElevatedButton.icon(
                      onPressed: () => _showEditSettingDialog(),
                      icon: const Icon(Icons.add),
                      label: const Text('Create Setting'),
                      style: ElevatedButton.styleFrom(
                        backgroundColor: Colors.brown,
                        foregroundColor: Colors.white,
                      ),
                    ),
                  ],
                ),
        ),
        Expanded(
          child: settingsList.isEmpty
              ? const Center(
                  child: Text('No configuration settings found. Create one above!'),
                )
              : ListView.builder(
                  itemCount: settingsList.length,
                  itemBuilder: (context, index) {
                    final item = settingsList[index];
                    return Card(
                      margin: const EdgeInsets.symmetric(horizontal: 16, vertical: 6),
                      child: ListTile(
                        leading: CircleAvatar(
                          backgroundColor: Colors.brown[100],
                          foregroundColor: Colors.brown[800],
                          child: const Icon(Icons.settings),
                        ),
                        title: Text(
                          item.key,
                          style: const TextStyle(fontWeight: FontWeight.bold, fontFamily: 'monospace'),
                        ),
                        subtitle: Container(
                          margin: const EdgeInsets.only(top: 6),
                          padding: const EdgeInsets.all(8),
                          decoration: BoxDecoration(
                            color: Colors.grey[100],
                            borderRadius: BorderRadius.circular(4),
                          ),
                          child: Text(
                            item.value,
                            maxLines: 3,
                            overflow: TextOverflow.ellipsis,
                            style: const TextStyle(fontFamily: 'monospace', fontSize: 12),
                          ),
                        ),
                        trailing: ConstrainedBox(
                          constraints: const BoxConstraints(maxWidth: 120),
                          child: Row(
                            mainAxisSize: MainAxisSize.min,
                            children: [
                              IconButton(
                                icon: const Icon(Icons.edit, color: Colors.blue),
                                onPressed: () => _showEditSettingDialog(item),
                              ),
                              IconButton(
                                icon: const Icon(Icons.delete, color: Colors.red),
                                onPressed: () => _deleteSetting(item.key),
                              ),
                            ],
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
}
