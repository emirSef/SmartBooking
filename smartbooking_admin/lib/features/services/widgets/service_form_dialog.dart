import 'package:flutter/material.dart';

import '../models/service_models.dart';

Future<ServiceFormData?> showServiceFormDialog({
  required BuildContext context,
  required List<ServiceCategoryItem> categories,
  ServiceItem? service,
}) {
  if (categories.isEmpty) {
    return showDialog<ServiceFormData>(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('No categories available'),
        content: const Text(
          'Create at least one active service category before adding services.',
        ),
        actions: [
          FilledButton(
            onPressed: () => Navigator.of(context).pop(),
            child: const Text('OK'),
          ),
        ],
      ),
    );
  }

  return showDialog<ServiceFormData>(
    context: context,
    builder: (context) => _ServiceFormDialog(
      categories: categories,
      service: service,
    ),
  );
}

class _ServiceFormDialog extends StatefulWidget {
  const _ServiceFormDialog({
    required this.categories,
    this.service,
  });

  final List<ServiceCategoryItem> categories;
  final ServiceItem? service;

  @override
  State<_ServiceFormDialog> createState() => _ServiceFormDialogState();
}

class _ServiceFormDialogState extends State<_ServiceFormDialog> {
  final _formKey = GlobalKey<FormState>();
  late final TextEditingController _nameController;
  late final TextEditingController _descriptionController;
  late final TextEditingController _priceController;
  late final TextEditingController _durationController;
  late final TextEditingController _imageUrlController;
  late String? _selectedCategoryId;
  late bool _isActive;

  bool get _isEdit => widget.service != null;

  @override
  void initState() {
    super.initState();
    final service = widget.service;
    _nameController = TextEditingController(text: service?.name ?? '');
    _descriptionController = TextEditingController(text: service?.description ?? '');
    _priceController = TextEditingController(
      text: service != null ? service.price.toStringAsFixed(2) : '',
    );
    _durationController = TextEditingController(
      text: service?.durationMinutes.toString() ?? '',
    );
    _imageUrlController = TextEditingController(text: service?.imageUrl ?? '');
    _selectedCategoryId = service?.serviceCategoryId ?? widget.categories.first.id;
    _isActive = service?.isActive ?? true;
  }

  @override
  void dispose() {
    _nameController.dispose();
    _descriptionController.dispose();
    _priceController.dispose();
    _durationController.dispose();
    _imageUrlController.dispose();
    super.dispose();
  }

  String? _validateImageUrl(String? value) {
    final text = value?.trim() ?? '';
    if (text.isEmpty) {
      return null; // Optional field.
    }
    if (text.length > 500) {
      return 'Image URL must be at most 500 characters.';
    }
    final uri = Uri.tryParse(text);
    if (uri == null ||
        !uri.hasScheme ||
        (uri.scheme != 'http' && uri.scheme != 'https') ||
        !uri.hasAuthority) {
      return 'Enter a valid http(s) image URL.';
    }
    return null;
  }

  void _submit() {
    if (!(_formKey.currentState?.validate() ?? false)) {
      return;
    }

    if (_selectedCategoryId == null) {
      return;
    }

    final imageUrl = _imageUrlController.text.trim();
    Navigator.of(context).pop(
      ServiceFormData(
        name: _nameController.text,
        description: _descriptionController.text,
        serviceCategoryId: _selectedCategoryId!,
        price: double.parse(_priceController.text.trim()),
        durationMinutes: int.parse(_durationController.text.trim()),
        isActive: _isActive,
        imageUrl: imageUrl.isEmpty ? null : imageUrl,
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return AlertDialog(
      title: Text(_isEdit ? 'Edit Service' : 'Create Service'),
      content: SizedBox(
        width: 480,
        child: Form(
          key: _formKey,
          child: SingleChildScrollView(
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                TextFormField(
                  controller: _nameController,
                  decoration: const InputDecoration(labelText: 'Name'),
                  validator: (value) {
                    if (value == null || value.trim().isEmpty) {
                      return 'Name is required.';
                    }
                    if (value.trim().length > 200) {
                      return 'Name must be at most 200 characters.';
                    }
                    return null;
                  },
                ),
                const SizedBox(height: 12),
                TextFormField(
                  controller: _descriptionController,
                  maxLines: 3,
                  decoration: const InputDecoration(labelText: 'Description'),
                  validator: (value) {
                    if (value != null && value.length > 1000) {
                      return 'Description must be at most 1000 characters.';
                    }
                    return null;
                  },
                ),
                const SizedBox(height: 12),
                DropdownButtonFormField<String>(
                  initialValue: _selectedCategoryId,
                  decoration: const InputDecoration(labelText: 'Category'),
                  items: widget.categories
                      .map(
                        (category) => DropdownMenuItem<String>(
                          value: category.id,
                          child: Text(category.name),
                        ),
                      )
                      .toList(),
                  onChanged: (value) => setState(() => _selectedCategoryId = value),
                  validator: (value) {
                    if (value == null || value.isEmpty) {
                      return 'Category is required.';
                    }
                    return null;
                  },
                ),
                const SizedBox(height: 12),
                TextFormField(
                  controller: _priceController,
                  keyboardType: const TextInputType.numberWithOptions(decimal: true),
                  decoration: const InputDecoration(
                    labelText: 'Price',
                    suffixText: 'KM',
                  ),
                  validator: (value) {
                    final price = double.tryParse(value?.trim() ?? '');
                    if (price == null || price <= 0) {
                      return 'Price must be greater than 0.';
                    }
                    return null;
                  },
                ),
                const SizedBox(height: 12),
                TextFormField(
                  controller: _durationController,
                  keyboardType: TextInputType.number,
                  decoration: const InputDecoration(labelText: 'Duration (minutes)'),
                  validator: (value) {
                    final duration = int.tryParse(value?.trim() ?? '');
                    if (duration == null || duration <= 0) {
                      return 'Duration must be greater than 0.';
                    }
                    return null;
                  },
                ),
                const SizedBox(height: 12),
                TextFormField(
                  controller: _imageUrlController,
                  keyboardType: TextInputType.url,
                  decoration: const InputDecoration(
                    labelText: 'Image URL (optional)',
                    hintText: 'https://example.com/service.jpg',
                    prefixIcon: Icon(Icons.image_outlined),
                  ),
                  validator: _validateImageUrl,
                  onChanged: (_) => setState(() {}),
                ),
                _ServiceImagePreview(url: _imageUrlController.text.trim()),
                if (_isEdit) ...[
                  const SizedBox(height: 12),
                  SwitchListTile(
                    contentPadding: EdgeInsets.zero,
                    title: const Text('Active'),
                    value: _isActive,
                    onChanged: (value) => setState(() => _isActive = value),
                  ),
                ],
              ],
            ),
          ),
        ),
      ),
      actions: [
        TextButton(
          onPressed: () => Navigator.of(context).pop(),
          child: const Text('Cancel'),
        ),
        FilledButton(
          onPressed: _submit,
          child: Text(_isEdit ? 'Save Changes' : 'Create Service'),
        ),
      ],
    );
  }
}

class _ServiceImagePreview extends StatelessWidget {
  const _ServiceImagePreview({required this.url});

  final String url;

  bool get _isValid {
    if (url.isEmpty) {
      return false;
    }
    final uri = Uri.tryParse(url);
    return uri != null &&
        (uri.scheme == 'http' || uri.scheme == 'https') &&
        uri.hasAuthority;
  }

  @override
  Widget build(BuildContext context) {
    if (!_isValid) {
      return const SizedBox.shrink();
    }

    return Padding(
      padding: const EdgeInsets.only(top: 12),
      child: ClipRRect(
        borderRadius: BorderRadius.circular(10),
        child: Image.network(
          url,
          height: 120,
          width: double.infinity,
          fit: BoxFit.cover,
          errorBuilder: (context, error, stackTrace) => Container(
            height: 120,
            alignment: Alignment.center,
            color: Colors.black.withValues(alpha: 0.04),
            child: const Text('Preview unavailable for this URL'),
          ),
        ),
      ),
    );
  }
}
