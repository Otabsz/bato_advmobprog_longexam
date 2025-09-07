import 'dart:async';
import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import '../models/item_model.dart';
import '../services/item_service.dart';
import '../widgets/custom_text.dart';
import 'detail_screen.dart';

class ArchiveScreen extends StatefulWidget {
  const ArchiveScreen({super.key});

  @override
  State<ArchiveScreen> createState() => _ArchiveScreenState();
}

class _ArchiveScreenState extends State<ArchiveScreen> {
  final _svc = ItemService();
  final List<Item> _archivedItems = [];
  late Future<void> _loadFuture;

  @override
  void initState() {
    super.initState();
    _loadFuture = _loadArchivedItems();
  }

  Future<void> _loadArchivedItems() async {
    final res = await _svc.getAllItem();
    final list = (res['items'] ?? res) as dynamic;
    final List data = list is List ? list : (list['data'] ?? []);
    
    // Filter only inactive items
    final inactiveItems = data
        .map<Item>((e) => Item.fromJson(e))
        .where((item) => _isInactive(item))
        .toList();
    
    _archivedItems
      ..clear()
      ..addAll(inactiveItems);
    setState(() {});
  }

  bool _isInactive(Item item) {
    // Check if item is inactive based on isActive field
    return !item.isActive;
  }

  Future<void> _deleteItem(Item item) async {
    // Show confirmation dialog
    final confirmed = await showDialog<bool>(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('Delete Item'),
        content: Text('Are you sure you want to permanently delete "${item.name}"?'),
        actions: [
          TextButton(
            onPressed: () => Navigator.of(context).pop(false),
            child: const Text('Cancel'),
          ),
          TextButton(
            onPressed: () => Navigator.of(context).pop(true),
            style: TextButton.styleFrom(foregroundColor: Colors.red),
            child: const Text('Delete'),
          ),
        ],
      ),
    );

    if (confirmed != true) return;

    try {
      // Show loading indicator
      showDialog(
        context: context,
        barrierDismissible: false,
        builder: (context) => const Center(
          child: CircularProgressIndicator(),
        ),
      );

      await _svc.deleteItem(item.iid, {});
      
      if (mounted) {
        Navigator.of(context).pop(); // Close loading dialog
        setState(() {
          _archivedItems.removeWhere((e) => e.iid == item.iid);
        });
        
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text('${item.name} has been deleted'),
            backgroundColor: Colors.green,
          ),
        );
      }
    } catch (e) {
      if (mounted) {
        Navigator.of(context).pop(); // Close loading dialog
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text('Failed to delete item: $e'),
            backgroundColor: Colors.red,
          ),
        );
      }
    }
  }

  Future<void> _restoreItem(Item item) async {
    try {
      // Show loading indicator
      showDialog(
        context: context,
        barrierDismissible: false,
        builder: (context) => const Center(
          child: CircularProgressIndicator(),
        ),
      );

      // Update item to make it active
      final updatedData = {
        'name': item.name,
        'description': item.description,
        'photoUrl': item.photoUrl,
        'qtyTotal': int.parse(item.qtyTotal),
        'qtyAvailable': int.parse(item.qtyAvailable),
        'isActive': true,
      };

      await _svc.updateItem(item.iid, updatedData);
      
      if (mounted) {
        Navigator.of(context).pop(); // Close loading dialog
        setState(() {
          _archivedItems.removeWhere((e) => e.iid == item.iid);
        });
        
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text('${item.name} has been restored'),
            backgroundColor: Colors.green,
          ),
        );
      }
    } catch (e) {
      if (mounted) {
        Navigator.of(context).pop(); // Close loading dialog
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text('Failed to restore item: $e'),
            backgroundColor: Colors.red,
          ),
        );
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: FutureBuilder<void>(
        future: _loadFuture,
        builder: (context, snap) {
          if (snap.connectionState == ConnectionState.waiting) {
            return Center(
              child: Padding(
                padding: EdgeInsets.only(top: 40.h),
                child: Column(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    CircularProgressIndicator.adaptive(strokeWidth: 3.sp),
                    SizedBox(height: 10.h),
                    const CustomText(text: 'Loading archived items...'),
                  ],
                ),
              ),
            );
          }

          if (snap.hasError) {
            return const Center(
              child: Padding(
                padding: EdgeInsets.all(16),
                child: CustomText(text: 'Failed to load archived items'),
              ),
            );
          }

          if (_archivedItems.isEmpty) {
            return const Center(
              child: Padding(
                padding: EdgeInsets.all(16),
                child: Column(
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: [
                    Icon(
                      Icons.archive_outlined,
                      size: 64,
                      color: Colors.grey,
                    ),
                    SizedBox(height: 16),
                    CustomText(
                      text: 'No archived items',
                      fontSize: 18,
                    ),
                    SizedBox(height: 8),
                    CustomText(
                      text: 'Inactive items will appear here',
                      fontSize: 14,
                      color: Colors.grey,
                    ),
                  ],
                ),
              ),
            );
          }

          return ListView.builder(
            padding: EdgeInsets.symmetric(vertical: 10.h, horizontal: 20.w),
            itemCount: _archivedItems.length,
            itemBuilder: (_, index) {
              final item = _archivedItems[index];
              final subtitle = item.description.isNotEmpty ? item.description.first : '';

              return Card(
                child: InkWell(
                  onTap: () async {
                    // Navigate to detail screen (read-only for archived items)
                    await Navigator.push(
                      context,
                      MaterialPageRoute(
                        builder: (_) => DetailScreen(item: item),
                      ),
                    );
                    
                    // Refresh the list in case item was restored from detail screen
                    _loadArchivedItems();
                  },
                  child: ListTile(
                    leading: Container(
                      width: 50,
                      height: 50,
                      decoration: BoxDecoration(
                        color: Colors.grey[300],
                        borderRadius: BorderRadius.circular(8),
                      ),
                      child: item.photoUrl.isNotEmpty
                          ? ClipRRect(
                              borderRadius: BorderRadius.circular(8),
                              child: Image.network(
                                item.photoUrl,
                                fit: BoxFit.cover,
                                errorBuilder: (context, error, stackTrace) {
                                  return const Icon(Icons.image_not_supported);
                                },
                              ),
                            )
                          : const Icon(Icons.image_not_supported),
                    ),
                    title: CustomText(
                      text: item.name.isEmpty ? 'Untitled' : item.name,
                      fontSize: 17,
                      fontWeight: FontWeight.bold,
                      maxLines: 2,
                    ),
                    subtitle: CustomText(
                      text: subtitle,
                      maxLines: 2,
                      color: Colors.grey[600],
                    ),
                    trailing: Row(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        // Restore button
                        IconButton(
                          onPressed: () => _restoreItem(item),
                          icon: const Icon(Icons.restore, color: Colors.green),
                          tooltip: 'Restore item',
                        ),
                        // Delete button
                        IconButton(
                          onPressed: () => _deleteItem(item),
                          icon: const Icon(Icons.delete_forever, color: Colors.red),
                          tooltip: 'Delete permanently',
                        ),
                      ],
                    ),
                  ),
                ),
              );
            },
          );
        },
      ),
    );
  }
}
