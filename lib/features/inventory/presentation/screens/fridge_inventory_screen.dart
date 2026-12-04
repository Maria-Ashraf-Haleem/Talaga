import 'package:flutter/material.dart';
import '../../../../app/router.dart';
import '../../../../app/theme/app_colors.dart';
import '../../../../app/theme/app_text_styles.dart';
import '../../../auth/data/auth_repository.dart';
import '../../data/product_repository.dart';
import '../../domain/models/product_item.dart';
import '../widgets/inventory_filter_sheet.dart';

class FridgeInventoryScreen extends StatefulWidget {
  final VoidCallback? onBackToHome;

  const FridgeInventoryScreen({
    super.key,
    this.onBackToHome,
  });

  @override
  State<FridgeInventoryScreen> createState() => _FridgeInventoryScreenState();
}

class _FridgeInventoryScreenState extends State<FridgeInventoryScreen> {
  String _selectedCategory = 'All';
  String _selectedSort = 'Name (A - Z)';
  String _searchQuery = '';

  final List<String> _quickCategories = const [
    'All',
    'Dairy',
    'Beverages',
    'Snacks',
    'Fruits',
  ];

  @override
  void initState() {
    super.initState();
    ProductRepository.instance.seedDefaultProductsIfNeeded();
  }

  Future<void> _openFilterModal() async {
    final result = await showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      backgroundColor: Colors.transparent,
      builder: (_) => InventoryFilterSheet(
        initialCategory: _selectedCategory,
        initialSort: _selectedSort,
      ),
    );

    if (result is Map<String, String>) {
      setState(() {
        _selectedCategory = result['category'] ?? 'All';
        _selectedSort = result['sort'] ?? 'Name (A - Z)';
      });
    }
  }
  void _showBuySheet(ProductItem product) {
    int buyQty = 1;
    bool isBuying = false;
    String paymentMethod = 'Visa';
    final cardController = TextEditingController();
    final expiryController = TextEditingController();
    final cvvController = TextEditingController();

    showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      backgroundColor: Colors.white,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(22)),
      ),
      builder: (ctx) {
        return StatefulBuilder(
          builder: (context, setModalState) {
            final total = product.price * buyQty;
            return Padding(
              padding: EdgeInsets.only(
                left: 20,
                right: 20,
                top: 20,
                bottom: MediaQuery.of(ctx).viewInsets.bottom + 20,
              ),
              child: SingleChildScrollView(
                child: Column(
                  mainAxisSize: MainAxisSize.min,
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Center(
                      child: Column(
                        children: [
                          Text('Buy ${product.name}', style: AppTextStyles.h2),
                          const SizedBox(height: 4),
                          Text(
                            '${product.price.toStringAsFixed(0)} EGP / ${product.unit} • Available: ${product.stockCount}',
                            style:
                            const TextStyle(color: AppColors.textSecondary),
                          ),
                        ],
                      ),
                    ),
                    const SizedBox(height: 16),

                    // Quantity Selector
                    Row(
                      mainAxisAlignment: MainAxisAlignment.center,
                      children: [
                        IconButton(
                          onPressed: buyQty > 1
                              ? () => setModalState(() => buyQty--)
                              : null,
                          icon:
                          const Icon(Icons.remove_circle_outline, size: 30),
                        ),
                        Padding(
                          padding: const EdgeInsets.symmetric(horizontal: 20),
                          child: Text(
                            '$buyQty',
                            style: const TextStyle(
                              fontSize: 22,
                              fontWeight: FontWeight.w800,
                            ),
                          ),
                        ),
                        IconButton(
                          onPressed: buyQty < product.stockCount
                              ? () => setModalState(() => buyQty++)
                              : null,
                          icon: const Icon(Icons.add_circle_outline, size: 30),
                        ),
                      ],
                    ),
                    const SizedBox(height: 14),

                    // Payment Method Selector
                    const Text(
                      'Payment Method',
                      style: TextStyle(
                        fontSize: 13.5,
                        fontWeight: FontWeight.w700,
                        color: AppColors.textPrimary,
                      ),
                    ),
                    const SizedBox(height: 8),
                    Row(
                      children: [
                        Expanded(
                          child: GestureDetector(
                            onTap: () =>
                                setModalState(() => paymentMethod = 'Visa'),
                            child: Container(
                              padding: const EdgeInsets.symmetric(vertical: 12),
                              decoration: BoxDecoration(
                                color: paymentMethod == 'Visa'
                                    ? AppColors.softGreenBg
                                    : AppColors.scaffoldBg,
                                borderRadius: BorderRadius.circular(12),
                                border: Border.all(
                                  color: paymentMethod == 'Visa'
                                      ? AppColors.primary
                                      : AppColors.border,
                                ),
                              ),
                              child: Row(
                                mainAxisAlignment: MainAxisAlignment.center,
                                children: const [
                                  Icon(Icons.credit_card_rounded,
                                      color: AppColors.primary, size: 20),
                                  SizedBox(width: 6),
                                  Text(
                                    'Visa / Card',
                                    style: TextStyle(
                                      fontWeight: FontWeight.w700,
                                      fontSize: 13,
                                    ),
                                  ),
                                ],
                              ),
                            ),
                          ),
                        ),
                        const SizedBox(width: 10),
                        Expanded(
                          child: GestureDetector(
                            onTap: () =>
                                setModalState(() => paymentMethod = 'Cash'),
                            child: Container(
                              padding: const EdgeInsets.symmetric(vertical: 12),
                              decoration: BoxDecoration(
                                color: paymentMethod == 'Cash'
                                    ? AppColors.softGreenBg
                                    : AppColors.scaffoldBg,
                                borderRadius: BorderRadius.circular(12),
                                border: Border.all(
                                  color: paymentMethod == 'Cash'
                                      ? AppColors.primary
                                      : AppColors.border,
                                ),
                              ),
                              child: Row(
                                mainAxisAlignment: MainAxisAlignment.center,
                                children: const [
                                  Icon(Icons.payments_outlined,
                                      color: AppColors.primary, size: 20),
                                  SizedBox(width: 6),
                                  Text(
                                    'Cash / Wallet',
                                    style: TextStyle(
                                      fontWeight: FontWeight.w700,
                                      fontSize: 13,
                                    ),
                                  ),
                                ],
                              ),
                            ),
                          ),
                        ),
                      ],
                    ),

                    // Visa Card Input Fields
                    if (paymentMethod == 'Visa') ...[
                      const SizedBox(height: 12),
                      TextField(
                        controller: cardController,
                        keyboardType: TextInputType.number,
                        maxLength: 16,
                        decoration: InputDecoration(
                          labelText: 'Card Number',
                          hintText: '4532 •••• •••• 1234',
                          counterText: '',
                          prefixIcon: const Icon(Icons.credit_card),
                          border: OutlineInputBorder(
                            borderRadius: BorderRadius.circular(12),
                          ),
                          isDense: true,
                        ),
                      ),
                      const SizedBox(height: 10),
                      Row(
                        children: [
                          Expanded(
                            child: TextField(
                              controller: expiryController,
                              keyboardType: TextInputType.datetime,
                              decoration: InputDecoration(
                                labelText: 'MM/YY',
                                hintText: '12/28',
                                border: OutlineInputBorder(
                                  borderRadius: BorderRadius.circular(12),
                                ),
                                isDense: true,
                              ),
                            ),
                          ),
                          const SizedBox(width: 10),
                          Expanded(
                            child: TextField(
                              controller: cvvController,
                              keyboardType: TextInputType.number,
                              obscureText: true,
                              maxLength: 3,
                              decoration: InputDecoration(
                                labelText: 'CVV',
                                hintText: '123',
                                counterText: '',
                                border: OutlineInputBorder(
                                  borderRadius: BorderRadius.circular(12),
                                ),
                                isDense: true,
                              ),
                            ),
                          ),
                        ],
                      ),
                    ],

                    const SizedBox(height: 18),
                    SizedBox(
                      width: double.infinity,
                      height: 48,
                      child: ElevatedButton(
                        onPressed: isBuying
                            ? null
                            : () async {
                          if (paymentMethod == 'Visa' &&
                              cardController.text.trim().length < 12) {
                            ScaffoldMessenger.of(this.context)
                                .showSnackBar(
                              const SnackBar(
                                content: Text(
                                  'Please enter a valid card number.',
                                ),
                                backgroundColor: Colors.redAccent,
                              ),
                            );
                            return;
                          }

                          setModalState(() => isBuying = true);
                          try {
                            final orderCode = await ProductRepository
                                .instance
                                .purchaseProduct(
                              product: product,
                              buyQuantity: buyQty,
                              paymentMethod: paymentMethod,
                            );
                            if (!ctx.mounted) return;
                            Navigator.pop(ctx);
                            _showReceiptDialog(
                              productName: product.name,
                              qty: buyQty,
                              total: total,
                              paymentMethod: paymentMethod,
                              orderCode: orderCode,
                            );
                          } catch (e) {
                            setModalState(() => isBuying = false);
                            if (!ctx.mounted) return;
                            ScaffoldMessenger.of(this.context)
                                .showSnackBar(
                              SnackBar(
                                content: Text(e.toString()),
                                backgroundColor: Colors.redAccent,
                              ),
                            );
                          }
                        },
                        style: ElevatedButton.styleFrom(
                          backgroundColor: AppColors.primary,
                          shape: RoundedRectangleBorder(
                            borderRadius: BorderRadius.circular(12),
                          ),
                        ),
                        child: isBuying
                            ? const CircularProgressIndicator(
                          color: Colors.white,
                        )
                            : Text(
                          'Pay ${total.toStringAsFixed(0)} EGP ($paymentMethod)',
                          style: const TextStyle(
                            color: Colors.white,
                            fontWeight: FontWeight.w700,
                            fontSize: 15,
                          ),
                        ),
                      ),
                    ),
                  ],
                ),
              ),
            );
          },
        );
      },
    );
  }

  void _showReceiptDialog({
    required String productName,
    required int qty,
    required double total,
    required String paymentMethod,
    required String orderCode,
  }) {
    showDialog(
      context: context,
      builder: (ctx) => AlertDialog(
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(20)),
        content: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            const CircleAvatar(
              radius: 28,
              backgroundColor: AppColors.softGreenBg,
              child: Icon(
                Icons.check_circle_rounded,
                color: AppColors.primary,
                size: 38,
              ),
            ),
            const SizedBox(height: 12),
            const Text('Payment Successful!', style: AppTextStyles.h2),
            const SizedBox(height: 6),
            Text(
              '${qty}x $productName • ${total.toStringAsFixed(0)} EGP ($paymentMethod)',
              textAlign: TextAlign.center,
              style: const TextStyle(color: AppColors.textSecondary),
            ),
            const SizedBox(height: 14),
            Container(
              width: double.infinity,
              padding: const EdgeInsets.symmetric(vertical: 12),
              decoration: BoxDecoration(
                color: AppColors.scaffoldBg,
                borderRadius: BorderRadius.circular(12),
                border: Border.all(color: AppColors.border),
              ),
              child: Column(
                children: [
                  const Text(
                    'FRIDGE UNLOCK CODE',
                    style: TextStyle(
                      fontSize: 11,
                      fontWeight: FontWeight.w700,
                      color: AppColors.textSecondary,
                    ),
                  ),
                  const SizedBox(height: 4),
                  Text(
                    orderCode,
                    style: const TextStyle(
                      fontSize: 22,
                      fontWeight: FontWeight.w800,
                      letterSpacing: 2,
                      color: AppColors.primary,
                    ),
                  ),
                ],
              ),
            ),
          ],
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(ctx),
            child: const Text(
              'Done',
              style: TextStyle(
                fontWeight: FontWeight.w700,
                color: AppColors.primary,
              ),
            ),
          ),
        ],
      ),
    );
  }
  @override
  Widget build(BuildContext context) {
    final isAdmin = AuthRepository.instance.isAdmin;

    return Scaffold(
      backgroundColor: AppColors.scaffoldBg,
      // Only Admin can add new products to the fridge
      floatingActionButton: isAdmin
          ? FloatingActionButton(
        onPressed: () {
          Navigator.pushNamed(context, AppRouter.addEditProduct);
        },
        backgroundColor: AppColors.primary,
        elevation: 4,
        shape: const CircleBorder(),
        child:
        const Icon(Icons.add_rounded, color: Colors.white, size: 28),
      )
          : null,
      body: SafeArea(
        child: Padding(
          padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 12),
          child: Column(
            children: [
              // Top AppBar Row
              Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  if (isAdmin)
                    IconButton(
                      onPressed: () {
                        if (widget.onBackToHome != null) {
                          widget.onBackToHome!();
                        } else if (Navigator.canPop(context)) {
                          Navigator.pop(context);
                        }
                      },
                      icon: const Icon(
                        Icons.arrow_back_ios_new_rounded,
                        size: 18,
                        color: AppColors.textPrimary,
                      ),
                    )
                  else
                    const SizedBox(width: 40),
                  Text(
                    isAdmin ? 'Manage Products' : 'Talaga Fridge Shop',
                    style: AppTextStyles.h2,
                  ),
                  IconButton(
                    onPressed: _openFilterModal,
                    icon: const Icon(
                      Icons.tune_rounded,
                      size: 20,
                      color: AppColors.textPrimary,
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 10),

              // Search Bar
              Container(
                height: 46,
                padding: const EdgeInsets.symmetric(horizontal: 14),
                decoration: BoxDecoration(
                  color: Colors.white,
                  borderRadius: BorderRadius.circular(14),
                  border: Border.all(color: AppColors.border),
                ),
                child: Row(
                  children: [
                    const Icon(
                      Icons.search_rounded,
                      color: AppColors.textHint,
                      size: 20,
                    ),
                    const SizedBox(width: 8),
                    Expanded(
                      child: TextField(
                        onChanged: (value) {
                          setState(() => _searchQuery = value);
                        },
                        decoration: const InputDecoration(
                          hintText: 'Search products...',
                          hintStyle: TextStyle(
                            fontSize: 13.5,
                            color: AppColors.textHint,
                          ),
                          border: InputBorder.none,
                          isDense: true,
                        ),
                      ),
                    ),
                  ],
                ),
              ),
              const SizedBox(height: 14),

              // Quick Category Chips
              SizedBox(
                height: 36,
                child: ListView.separated(
                  scrollDirection: Axis.horizontal,
                  itemCount: _quickCategories.length,
                  separatorBuilder: (_, __) => const SizedBox(width: 8),
                  itemBuilder: (context, index) {
                    final category = _quickCategories[index];
                    final isSelected = _selectedCategory == category;
                    return GestureDetector(
                      onTap: () => setState(() => _selectedCategory = category),
                      child: Container(
                        padding: const EdgeInsets.symmetric(
                          horizontal: 16,
                          vertical: 7,
                        ),
                        decoration: BoxDecoration(
                          color: isSelected ? AppColors.primary : Colors.white,
                          borderRadius: BorderRadius.circular(20),
                          border: Border.all(
                            color: isSelected
                                ? AppColors.primary
                                : AppColors.border,
                          ),
                        ),
                        child: Center(
                          child: Text(
                            category,
                            style: TextStyle(
                              fontSize: 12.5,
                              fontWeight: FontWeight.w600,
                              color: isSelected
                                  ? Colors.white
                                  : AppColors.textSecondary,
                            ),
                          ),
                        ),
                      ),
                    );
                  },
                ),
              ),
              const SizedBox(height: 14),

              // Real-time Products List from Firestore
              Expanded(
                child: Container(
                  padding: const EdgeInsets.symmetric(
                    horizontal: 14,
                    vertical: 8,
                  ),
                  decoration: BoxDecoration(
                    color: Colors.white,
                    borderRadius: BorderRadius.circular(20),
                  ),
                  child: StreamBuilder<List<ProductItem>>(
                    stream: ProductRepository.instance.getProductsStream(),
                    builder: (context, snapshot) {
                      if (snapshot.connectionState == ConnectionState.waiting) {
                        return const Center(child: CircularProgressIndicator());
                      }

                      final allItems = snapshot.data ?? [];
                      final items = allItems.where((item) {
                        final matchesCategory = _selectedCategory == 'All' ||
                            item.category == _selectedCategory;
                        final matchesSearch = _searchQuery.isEmpty ||
                            item.name
                                .toLowerCase()
                                .contains(_searchQuery.toLowerCase());
                        return matchesCategory && matchesSearch;
                      }).toList();

                      if (items.isEmpty) {
                        return const Center(
                          child: Text('No products available right now.'),
                        );
                      }

                      return ListView.separated(
                        itemCount: items.length,
                        separatorBuilder: (_, __) => const Divider(
                          color: AppColors.divider,
                          height: 16,
                        ),
                        itemBuilder: (context, index) {
                          final product = items[index];
                          final isOutOfStock = product.stockCount <= 0;

                          return InkWell(
                            onTap: () {
                              if (isAdmin) {
                                Navigator.pushNamed(
                                  context,
                                  AppRouter.addEditProduct,
                                  arguments: product,
                                );
                              } else if (!isOutOfStock) {
                                _showBuySheet(product);
                              }
                            },
                            borderRadius: BorderRadius.circular(12),
                            child: Padding(
                              padding: const EdgeInsets.symmetric(vertical: 6),
                              child: Row(
                                children: [
                                  Container(
                                    width: 52,
                                    height: 52,
                                    decoration: BoxDecoration(
                                      color: product.bgColor,
                                      borderRadius: BorderRadius.circular(14),
                                    ),
                                    child: Center(
                                      child: Text(
                                        product.emoji,
                                        style: const TextStyle(fontSize: 28),
                                      ),
                                    ),
                                  ),
                                  const SizedBox(width: 14),
                                  Expanded(
                                    child: Column(
                                      crossAxisAlignment:
                                      CrossAxisAlignment.start,
                                      children: [
                                        Text(
                                          product.name,
                                          style: const TextStyle(
                                            fontSize: 15,
                                            fontWeight: FontWeight.w700,
                                            color: AppColors.textPrimary,
                                          ),
                                        ),
                                        const SizedBox(height: 2),
                                        Text(
                                          '${product.price.toStringAsFixed(0)} EGP',
                                          style: const TextStyle(
                                            fontSize: 13.5,
                                            fontWeight: FontWeight.w800,
                                            color: AppColors.primary,
                                          ),
                                        ),
                                        const SizedBox(height: 2),
                                        Text(
                                          isOutOfStock
                                              ? 'Out of Stock'
                                              : 'Available: ${product.fullQuantity}',
                                          style: TextStyle(
                                            fontSize: 12,
                                            fontWeight: FontWeight.w600,
                                            color: isOutOfStock
                                                ? AppColors.danger
                                                : AppColors.textSecondary,
                                          ),
                                        ),
                                      ],
                                    ),
                                  ),
                                  if (isAdmin)
                                    Row(
                                      mainAxisSize: MainAxisSize.min,
                                      children: [
                                        IconButton(
                                          icon: const Icon(
                                            Icons.edit_outlined,
                                            color: AppColors.primary,
                                            size: 20,
                                          ),
                                          onPressed: () {
                                            Navigator.pushNamed(
                                              context,
                                              AppRouter.addEditProduct,
                                              arguments: product,
                                            );
                                          },
                                        ),
                                        IconButton(
                                          icon: const Icon(
                                            Icons.delete_outline_rounded,
                                            color: AppColors.danger,
                                            size: 20,
                                          ),
                                          onPressed: () {
                                            ProductRepository.instance
                                                .deleteProduct(product.id);
                                          },
                                        ),
                                      ],
                                    )
                                  else
                                    ElevatedButton(
                                      onPressed: isOutOfStock
                                          ? null
                                          : () => _showBuySheet(product),
                                      style: ElevatedButton.styleFrom(
                                        backgroundColor: AppColors.primary,
                                        padding: const EdgeInsets.symmetric(
                                          horizontal: 16,
                                          vertical: 8,
                                        ),
                                        shape: RoundedRectangleBorder(
                                          borderRadius:
                                          BorderRadius.circular(10),
                                        ),
                                      ),
                                      child: Text(
                                        isOutOfStock ? 'Sold Out' : 'Buy',
                                        style: const TextStyle(
                                          color: Colors.white,
                                          fontWeight: FontWeight.w700,
                                          fontSize: 13,
                                        ),
                                      ),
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
              ),
            ],
          ),
        ),
      ),
    );
  }
}