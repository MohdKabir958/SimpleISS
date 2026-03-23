import 'dart:typed_data';

import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:image_picker/image_picker.dart';
import 'menu_management_provider.dart';
import 'menu_management_api.dart';
import '../dashboard/dashboard_provider.dart';
import '../../../shared/models/menu_item_model.dart';
import '../../../core/theme/app_colors.dart';

class MenuItemFormScreen extends ConsumerStatefulWidget {
  final MenuItemModel? item;
  final String? categoryId;

  const MenuItemFormScreen({super.key, this.item, this.categoryId});

  @override
  ConsumerState<MenuItemFormScreen> createState() => _MenuItemFormScreenState();
}

class _MenuItemFormScreenState extends ConsumerState<MenuItemFormScreen> {
  final _formKey = GlobalKey<FormState>();
  late TextEditingController _nameController;
  late TextEditingController _descriptionController;
  late TextEditingController _priceController;
  bool _isVeg = false;
  bool _isAvailable = true;
  Uint8List? _pickedImageBytes;
  String? _pickedImageName;

  @override
  void initState() {
    super.initState();
    _nameController = TextEditingController(text: widget.item?.name ?? '');
    _descriptionController = TextEditingController(text: widget.item?.description ?? '');
    _priceController = TextEditingController(text: widget.item?.price.toString() ?? '');
    _isVeg = widget.item?.isVeg ?? false;
    _isAvailable = widget.item?.isAvailable ?? true;
  }

  @override
  void dispose() {
    _nameController.dispose();
    _descriptionController.dispose();
    _priceController.dispose();
    super.dispose();
  }

  Future<void> _pickImage() async {
    final picker = ImagePicker();
    final x = await picker.pickImage(source: ImageSource.gallery, maxWidth: 2048, imageQuality: 85);
    if (x == null) return;
    final bytes = await x.readAsBytes();
    setState(() {
      _pickedImageBytes = bytes;
      _pickedImageName = x.name;
    });
  }

  Future<void> _save() async {
    if (!_formKey.currentState!.validate()) return;

    final categoryId = widget.categoryId ?? widget.item?.categoryId;
    if (categoryId == null || categoryId.isEmpty) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Missing category. Go back and add the item from a category.'), backgroundColor: AppColors.error),
      );
      return;
    }

    final price = double.parse(_priceController.text.trim());

    try {
      final api = ref.read(menuManagementApiProvider);
      if (widget.item != null) {
        await api.updateMenuItem(
          widget.item!.id,
          name: _nameController.text.trim(),
          description: _descriptionController.text.trim(),
          price: price,
          categoryId: categoryId,
          isVeg: _isVeg,
          isAvailable: _isAvailable,
          imageBytes: _pickedImageBytes,
          imageFilename: _pickedImageName,
        );
      } else {
        await api.createMenuItem(
          name: _nameController.text.trim(),
          description: _descriptionController.text.trim(),
          price: price,
          categoryId: categoryId,
          isVeg: _isVeg,
          isAvailable: _isAvailable,
          imageBytes: _pickedImageBytes,
          imageFilename: _pickedImageName,
        );
      }
      ref.invalidate(menuCategoriesProvider);
      ref.invalidate(dashboardStatsProvider);
      if (mounted) context.pop();
    } catch (e) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text('Error: $e'), backgroundColor: AppColors.error),
        );
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: Text(widget.item == null ? 'Add Menu Item' : 'Edit Menu Item'),
      ),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(16),
        child: Form(
          key: _formKey,
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              TextFormField(
                controller: _nameController,
                decoration: const InputDecoration(labelText: 'Item Name *'),
                validator: (v) => v == null || v.isEmpty ? 'Required' : null,
              ),
              const SizedBox(height: 16),
              TextFormField(
                controller: _descriptionController,
                decoration: const InputDecoration(labelText: 'Description'),
                maxLines: 3,
              ),
              const SizedBox(height: 16),
              TextFormField(
                controller: _priceController,
                decoration: const InputDecoration(labelText: 'Price *', prefixText: '₹ '),
                keyboardType: const TextInputType.numberWithOptions(decimal: true),
                validator: (v) {
                  if (v == null || v.isEmpty) return 'Required';
                  if (double.tryParse(v) == null) return 'Invalid number';
                  return null;
                },
              ),
              const SizedBox(height: 16),
              Text('Photo (optional)', style: Theme.of(context).textTheme.titleSmall),
              const SizedBox(height: 8),
              Row(
                children: [
                  OutlinedButton.icon(
                    onPressed: _pickImage,
                    icon: const Icon(Icons.photo_library_outlined),
                    label: Text(_pickedImageBytes != null ? 'Change photo' : 'Upload photo'),
                  ),
                  if (_pickedImageBytes != null) ...[
                    const SizedBox(width: 12),
                    TextButton(
                      onPressed: () => setState(() {
                        _pickedImageBytes = null;
                        _pickedImageName = null;
                      }),
                      child: const Text('Clear'),
                    ),
                  ],
                ],
              ),
              if (_pickedImageBytes != null)
                Padding(
                  padding: const EdgeInsets.only(top: 12),
                  child: ClipRRect(
                    borderRadius: BorderRadius.circular(8),
                    child: Image.memory(_pickedImageBytes!, height: 120, fit: BoxFit.cover),
                  ),
                )
              else if (widget.item?.imageUrl != null && widget.item!.imageUrl!.isNotEmpty)
                Padding(
                  padding: const EdgeInsets.only(top: 12),
                  child: Text(
                    'Current image is saved. Upload a new photo to replace it.',
                    style: TextStyle(fontSize: 12, color: Colors.grey[700]),
                  ),
                ),
              const SizedBox(height: 16),
              SwitchListTile(
                title: const Text('Vegetarian?'),
                value: _isVeg,
                onChanged: (v) => setState(() => _isVeg = v),
              ),
              SwitchListTile(
                title: const Text('Available?'),
                value: _isAvailable,
                onChanged: (v) => setState(() => _isAvailable = v),
              ),
              const SizedBox(height: 32),
              ElevatedButton(
                onPressed: _save,
                child: const Text('Save Item'),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
