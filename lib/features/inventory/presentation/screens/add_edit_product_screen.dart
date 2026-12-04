import 'package:flutter/material.dart';
import '../../../../app/theme/app_colors.dart';
import '../../../../app/theme/app_text_styles.dart';
import '../../../../core/widgets/custom_text_field.dart';
import '../../../../core/widgets/primary_button.dart';
import '../../data/product_repository.dart';
import '../../domain/models/product_item.dart';

class AddEditProductScreen extends StatefulWidget {
  final ProductItem? product;

  const AddEditProductScreen({
    super.key,
    this.product,
  });

  @override
  State<AddEditProductScreen> createState() => _AddEditProductScreenState();
}

class _AddEditProductScreenState extends State<AddEditProductScreen> {
  late TextEditingController _nameController;
  late TextEditingController _priceController;
  late TextEditingController _quantityController;
  late TextEditingController _minQuantityController;
  late TextEditingController _expiryController;
  late TextEditingController _notesController;

  String _selectedCategory = 'Dairy';
  String _selectedUnit = 'pack';
  bool _isSaving = false;

  final List<String> _categories = const [
    'Dairy',
    'Beverages',
    'Snacks',
    'Fruits',
    'Vegetables',
    'Other',
  ];

  final List<String> _units = const [
    'pack',
    'liter',
    'pieces',
    'kg',
    'g',
  ];

  @override
  void initState() {
    super.initState();
    final p = widget.product;
    _nameController = TextEditingController(text: p?.name ?? '');
    _priceController = TextEditingController(
      text: p != null ? p.price.toStringAsFixed(0) : '',
    );
    _quantityController = TextEditingController(text: p?.quantity ?? '10');
    _minQuantityController = TextEditingController(
      text: p != null ? p.minQuantity.split(' ').first : '2',
    );
    _expiryController = TextEditingController(
      text: p?.expiryDateFormatted ?? '',
    );
    _notesController = TextEditingController(text: p?.notes ?? '');

    if (p != null && _categories.contains(p.category)) {
      _selectedCategory = p.category;
    }
    if (p != null && _units.contains(p.unit)) {
      _selectedUnit = p.unit;
    }
  }

  @override
  void dispose() {
    _nameController.dispose();
    _priceController.dispose();
    _quantityController.dispose();
    _minQuantityController.dispose();
    _expiryController.dispose();
    _notesController.dispose();
    super.dispose();
  }

  Future<void> _pickDate() async {
    final now = DateTime.now();
    final picked = await showDatePicker(
      context: context,
      initialDate: now.add(const Duration(days: 7)),
      firstDate: now,
      lastDate: DateTime(now.year + 5),
    );
    if (picked != null) {
      setState(() {
        _expiryController.text =
        '${picked.year}-${picked.month.toString().padLeft(2, '0')}-${picked.day.toString().padLeft(2, '0')}';
      });
    }
  }

  String _getEmoji(String name, String category) {
    final lower = name.toLowerCase();
    if (lower.contains('milk')) return '🥛';
    if (lower.contains('cheese')) return '🧀';
    if (lower.contains('yogurt')) return '🥣';
    if (lower.contains('juice') || lower.contains('mango')) return '🧃';
    if (lower.contains('water')) return '💧';
    if (category == 'Dairy') return '🥛';
    if (category == 'Beverages') return '🥤';
    if (category == 'Fruits') return '🍎';
    return '📦';
  }

  Future<void> _saveProduct() async {
    final name = _nameController.text.trim();
    final price = double.tryParse(_priceController.text.trim());
    final qty = _quantityController.text.trim();

    if (name.isEmpty || price == null || qty.isEmpty) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text('Please enter product name, valid price, and quantity.'),
          backgroundColor: Colors.redAccent,
        ),
      );
      return;
    }

    setState(() => _isSaving = true);
    try {
      int daysLeft = 7;
      if (_expiryController.text.isNotEmpty) {
        final parsed = DateTime.tryParse(_expiryController.text);
        if (parsed != null) {
          daysLeft = parsed.difference(DateTime.now()).inDays;
          if (daysLeft < 0) daysLeft = 0;
        }
      }

      final product = ProductItem(
        id: widget.product?.id ?? '',
        name: name,
        category: _selectedCategory,
        price: price,
        quantity: qty,
        unit: _selectedUnit,
        minQuantity:
        '${_minQuantityController.text.trim().isEmpty ? '2' : _minQuantityController.text.trim()} $_selectedUnit',
        expiryText: daysLeft == 0 ? 'Expires today' : 'Expires in $daysLeft days',
        expiryDateFormatted: _expiryController.text.trim(),
        daysLeft: daysLeft,
        notes: _notesController.text.trim(),
        emoji: _getEmoji(name, _selectedCategory),
        bgColor: widget.product?.bgColor ?? const Color(0xFFE3F2FD),
      );

      if (widget.product == null) {
        await ProductRepository.instance.addProduct(product);
      } else {
        await ProductRepository.instance.updateProduct(product);
      }

      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text(
            widget.product == null
                ? 'Product added to fridge!'
                : 'Product updated successfully!',
          ),
          backgroundColor: AppColors.primary,
        ),
      );
      Navigator.pop(context);
    } catch (e) {
      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text('Error: $e'),
          backgroundColor: Colors.redAccent,
        ),
      );
    } finally {
      if (mounted) setState(() => _isSaving = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    final isEditing = widget.product != null;

    return Scaffold(
      backgroundColor: AppColors.scaffoldBg,
      body: SafeArea(
        child: SingleChildScrollView(
          padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 12),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              // Top Bar
              Row(
                children: [
                  IconButton(
                    onPressed: () => Navigator.pop(context),
                    icon: const Icon(
                      Icons.arrow_back_ios_new_rounded,
                      size: 18,
                      color: AppColors.textPrimary,
                    ),
                  ),
                  Expanded(
                    child: Center(
                      child: Text(
                        isEditing ? 'Edit Product' : 'Add Product',
                        style: AppTextStyles.h2,
                      ),
                    ),
                  ),
                  if (isEditing)
                    IconButton(
                      onPressed: () async {
                        await ProductRepository.instance
                            .deleteProduct(widget.product!.id);
                        if (!context.mounted) return;
                        Navigator.pop(context);
                      },
                      icon: const Icon(
                        Icons.delete_outline_rounded,
                        color: AppColors.danger,
                      ),
                    )
                  else
                    const SizedBox(width: 40),
                ],
              ),
              const SizedBox(height: 12),

              // Main Form Container Card
              Container(
                padding: const EdgeInsets.all(16),
                decoration: BoxDecoration(
                  color: Colors.white,
                  borderRadius: BorderRadius.circular(20),
                ),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    // Product Name
                    const _FieldLabel('Product Name'),
                    const SizedBox(height: 6),
                    CustomTextField(
                      hintText: 'e.g. Full Cream Milk',
                      controller: _nameController,
                    ),
                    const SizedBox(height: 14),

                    // Price (EGP) & Category Row
                    Row(
                      children: [
                        Expanded(
                          flex: 2,
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              const _FieldLabel('Price (EGP)'),
                              const SizedBox(height: 6),
                              CustomTextField(
                                hintText: 'e.g. 45',
                                keyboardType: TextInputType.number,
                                controller: _priceController,
                              ),
                            ],
                          ),
                        ),
                        const SizedBox(width: 12),
                        Expanded(
                          flex: 3,
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              const _FieldLabel('Category'),
                              const SizedBox(height: 6),
                              _DropdownContainer(
                                value: _selectedCategory,
                                items: _categories,
                                onChanged: (val) {
                                  if (val != null) {
                                    setState(() => _selectedCategory = val);
                                  }
                                },
                              ),
                            ],
                          ),
                        ),
                      ],
                    ),
                    const SizedBox(height: 14),

                    // Quantity & Unit Row
                    Row(
                      children: [
                        Expanded(
                          flex: 3,
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              const _FieldLabel('Stock Quantity'),
                              const SizedBox(height: 6),
                              CustomTextField(
                                hintText: '10',
                                keyboardType: TextInputType.number,
                                controller: _quantityController,
                              ),
                            ],
                          ),
                        ),
                        const SizedBox(width: 12),
                        Expanded(
                          flex: 2,
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              const _FieldLabel('Unit'),
                              const SizedBox(height: 6),
                              _DropdownContainer(
                                value: _selectedUnit,
                                items: _units,
                                onChanged: (val) {
                                  if (val != null) {
                                    setState(() => _selectedUnit = val);
                                  }
                                },
                              ),
                            ],
                          ),
                        ),
                      ],
                    ),
                    const SizedBox(height: 14),

                    // Minimum Quantity
                    const _FieldLabel('Low Stock Alert Threshold'),
                    const SizedBox(height: 6),
                    CustomTextField(
                      hintText: 'e.g. 3',
                      keyboardType: TextInputType.number,
                      controller: _minQuantityController,
                    ),
                    const SizedBox(height: 14),

                    // Expiry Date
                    const _FieldLabel('Expiry Date'),
                    const SizedBox(height: 6),
                    GestureDetector(
                      onTap: _pickDate,
                      child: AbsorbPointer(
                        child: CustomTextField(
                          hintText: 'Select date',
                          controller: _expiryController,
                          suffixIcon: const Icon(
                            Icons.calendar_today_outlined,
                            size: 18,
                            color: AppColors.textSecondary,
                          ),
                        ),
                      ),
                    ),
                    const SizedBox(height: 14),

                    // Notes
                    const _FieldLabel('Notes (Optional)'),
                    const SizedBox(height: 6),
                    CustomTextField(
                      hintText: 'e.g. brand, size, etc.',
                      controller: _notesController,
                    ),
                    const SizedBox(height: 20),

                    // Save Product Button
                    _isSaving
                        ? const Center(child: CircularProgressIndicator())
                        : PrimaryButton(
                      text: isEditing ? 'Update Product' : 'Save Product',
                      onPressed: _saveProduct,
                    ),
                  ],
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class _FieldLabel extends StatelessWidget {
  final String text;
  const _FieldLabel(this.text);

  @override
  Widget build(BuildContext context) {
    return Text(
      text,
      style: const TextStyle(
        fontSize: 13,
        fontWeight: FontWeight.w600,
        color: AppColors.textPrimary,
      ),
    );
  }
}

class _DropdownContainer extends StatelessWidget {
  final String value;
  final List<String> items;
  final ValueChanged<String?> onChanged;

  const _DropdownContainer({
    required this.value,
    required this.items,
    required this.onChanged,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      height: 50,
      padding: const EdgeInsets.symmetric(horizontal: 14),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(12),
        border: Border.all(color: AppColors.border),
      ),
      child: DropdownButtonHideUnderline(
        child: DropdownButton<String>(
          value: value,
          isExpanded: true,
          icon: const Icon(
            Icons.keyboard_arrow_down_rounded,
            color: AppColors.textSecondary,
          ),
          style: const TextStyle(
            fontSize: 14,
            fontWeight: FontWeight.w500,
            color: AppColors.textPrimary,
          ),
          items: items
              .map(
                (item) => DropdownMenuItem(
              value: item,
              child: Text(item),
            ),
          )
              .toList(),
          onChanged: onChanged,
        ),
      ),
    );
  }
}