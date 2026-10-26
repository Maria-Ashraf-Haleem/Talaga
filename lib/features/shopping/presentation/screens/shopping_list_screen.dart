import 'package:flutter/material.dart';
import '../../../../app/theme/app_colors.dart';
import '../../../../app/theme/app_text_styles.dart';
import '../../../../core/widgets/primary_button.dart';
import '../../data/shopping_repository.dart';
import '../../domain/models/shopping_item.dart';
import '../widgets/add_shopping_item_sheet.dart';

class ShoppingListScreen extends StatefulWidget {
  final VoidCallback? onBackToHome;

  const ShoppingListScreen({
    super.key,
    this.onBackToHome,
  });

  @override
  State<ShoppingListScreen> createState() => _ShoppingListScreenState();
}

class _ShoppingListScreenState extends State<ShoppingListScreen> {
  final TextEditingController _addItemController = TextEditingController();
  final ShoppingRepository _repository = ShoppingRepository();
  String _selectedFilter = 'All';

  @override
  void initState() {
    super.initState();
    _repository.seedDefaultItemsIfNeeded();
  }

  @override
  void dispose() {
    _addItemController.dispose();
    super.dispose();
  }

  Future<void> _handlePlusButton() async {
    final text = _addItemController.text.trim();
    if (text.isNotEmpty) {
      _addItemController.clear();
      await _repository.addShoppingItem(
        ShoppingItem(
          id: '',
          name: text,
          quantity: 1,
          unit: 'piece',
        ),
      );
      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text('"$text" added to shopping list!'),
          backgroundColor: AppColors.primary,
          duration: const Duration(seconds: 1),
        ),
      );
    } else {
      // Open detailed bottom sheet to pick name, quantity, and unit
      showModalBottomSheet(
        context: context,
        isScrollControlled: true,
        backgroundColor: Colors.white,
        shape: const RoundedRectangleBorder(
          borderRadius: BorderRadius.vertical(top: Radius.circular(22)),
        ),
        builder: (_) => AddShoppingItemSheet(
          onItemAdded: (newItem) async {
            await _repository.addShoppingItem(newItem);
          },
        ),
      );
    }
  }

  String _getEmojiForName(String name) {
    final lower = name.toLowerCase();
    if (lower.contains('milk')) return '🥛';
    if (lower.contains('bread')) return '🍞';
    if (lower.contains('egg')) return '🥚';
    if (lower.contains('chicken') || lower.contains('meat')) return '🍗';
    if (lower.contains('tomato')) return '🍅';
    if (lower.contains('cheese')) return '🧀';
    if (lower.contains('apple') || lower.contains('fruit')) return '🍎';
    return '🛒';
  }

  Color _getBgColorForName(String name) {
    final lower = name.toLowerCase();
    if (lower.contains('milk')) return const Color(0xFFE3F2FD);
    if (lower.contains('bread')) return const Color(0xFFFFF8E1);
    if (lower.contains('egg')) return const Color(0xFFFFF3E0);
    if (lower.contains('chicken') || lower.contains('meat')) {
      return const Color(0xFFFCE4EC);
    }
    if (lower.contains('tomato')) return const Color(0xFFFFEBEE);
    return AppColors.softGreenBg;
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppColors.scaffoldBg,
      body: SafeArea(
        child: Padding(
          padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 12),
          child: Column(
            children: [
              // Top AppBar
              Row(
                children: [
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
                  ),
                  const Expanded(
                    child: Center(
                      child: Text(
                        'Shopping List',
                        style: AppTextStyles.h2,
                      ),
                    ),
                  ),
                  const SizedBox(width: 40),
                ],
              ),
              const SizedBox(height: 12),

              // Main White Card Container
              Expanded(
                child: Container(
                  padding: const EdgeInsets.all(16),
                  decoration: BoxDecoration(
                    color: Colors.white,
                    borderRadius: BorderRadius.circular(22),
                  ),
                  child: Column(
                    children: [
                      // Add Item Input Row + Working Green Plus Button
                      Row(
                        children: [
                          Expanded(
                            child: Container(
                              height: 44,
                              padding:
                              const EdgeInsets.symmetric(horizontal: 12),
                              decoration: BoxDecoration(
                                color: AppColors.scaffoldBg,
                                borderRadius: BorderRadius.circular(12),
                                border: Border.all(color: AppColors.border),
                              ),
                              child: Row(
                                children: [
                                  const Icon(
                                    Icons.add_shopping_cart_rounded,
                                    color: AppColors.textHint,
                                    size: 19,
                                  ),
                                  const SizedBox(width: 8),
                                  Expanded(
                                    child: TextField(
                                      controller: _addItemController,
                                      textInputAction: TextInputAction.done,
                                      onSubmitted: (_) => _handlePlusButton(),
                                      decoration: const InputDecoration(
                                        hintText:
                                        'Quick add item or tap + for details...',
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
                          ),
                          const SizedBox(width: 10),
                          Material(
                            color: AppColors.primary,
                            borderRadius: BorderRadius.circular(12),
                            child: InkWell(
                              onTap: _handlePlusButton,
                              borderRadius: BorderRadius.circular(12),
                              child: const SizedBox(
                                width: 44,
                                height: 44,
                                child: Icon(
                                  Icons.add_rounded,
                                  color: Colors.white,
                                  size: 24,
                                ),
                              ),
                            ),
                          ),
                        ],
                      ),
                      const SizedBox(height: 12),

                      // Filter Pills (All / To Buy / Purchased)
                      Row(
                        children: ['All', 'To Buy', 'Purchased'].map((filter) {
                          final isSelected = _selectedFilter == filter;
                          return Padding(
                            padding: const EdgeInsets.only(right: 8),
                            child: GestureDetector(
                              onTap: () =>
                                  setState(() => _selectedFilter = filter),
                              child: Container(
                                padding: const EdgeInsets.symmetric(
                                  horizontal: 14,
                                  vertical: 6,
                                ),
                                decoration: BoxDecoration(
                                  color: isSelected
                                      ? AppColors.primary
                                      : AppColors.scaffoldBg,
                                  borderRadius: BorderRadius.circular(16),
                                ),
                                child: Text(
                                  filter,
                                  style: TextStyle(
                                    fontSize: 12,
                                    fontWeight: FontWeight.w600,
                                    color: isSelected
                                        ? Colors.white
                                        : AppColors.textSecondary,
                                  ),
                                ),
                              ),
                            ),
                          );
                        }).toList(),
                      ),
                      const SizedBox(height: 12),

                      // Shopping Items List from Firestore
                      Expanded(
                        child: StreamBuilder<List<ShoppingItem>>(
                          stream: _repository.getShoppingListStream(),
                          builder: (context, snapshot) {
                            if (snapshot.connectionState ==
                                ConnectionState.waiting) {
                              return const Center(
                                child: CircularProgressIndicator(),
                              );
                            }

                            final allItems = snapshot.data ?? [];
                            final items = allItems.where((item) {
                              if (_selectedFilter == 'To Buy') {
                                return !item.isBought;
                              }
                              if (_selectedFilter == 'Purchased') {
                                return item.isBought;
                              }
                              return true;
                            }).toList();

                            if (items.isEmpty) {
                              return Center(
                                child: Column(
                                  mainAxisSize: MainAxisSize.min,
                                  children: const [
                                    Icon(
                                      Icons.shopping_basket_outlined,
                                      size: 42,
                                      color: AppColors.textHint,
                                    ),
                                    SizedBox(height: 8),
                                    Text(
                                      'No items in this list',
                                      style: TextStyle(
                                        color: AppColors.textSecondary,
                                      ),
                                    ),
                                  ],
                                ),
                              );
                            }

                            return ListView.separated(
                              itemCount: items.length,
                              separatorBuilder: (_, __) => const Divider(
                                color: AppColors.divider,
                                height: 16,
                              ),
                              itemBuilder: (context, index) {
                                final item = items[index];
                                return InkWell(
                                  onTap: () =>
                                      _repository.toggleItemBoughtStatus(item),
                                  borderRadius: BorderRadius.circular(12),
                                  child: Padding(
                                    padding:
                                    const EdgeInsets.symmetric(vertical: 4),
                                    child: Row(
                                      children: [
                                        GestureDetector(
                                          onTap: () => _repository
                                              .toggleItemBoughtStatus(item),
                                          child: Container(
                                            width: 22,
                                            height: 22,
                                            decoration: BoxDecoration(
                                              color: item.isBought
                                                  ? AppColors.primary
                                                  : Colors.white,
                                              borderRadius:
                                              BorderRadius.circular(6),
                                              border: Border.all(
                                                color: item.isBought
                                                    ? AppColors.primary
                                                    : AppColors.textHint,
                                                width: 1.5,
                                              ),
                                            ),
                                            child: item.isBought
                                                ? const Icon(
                                              Icons.check_rounded,
                                              size: 16,
                                              color: Colors.white,
                                            )
                                                : null,
                                          ),
                                        ),
                                        const SizedBox(width: 12),
                                        Container(
                                          width: 44,
                                          height: 44,
                                          decoration: BoxDecoration(
                                            color:
                                            _getBgColorForName(item.name),
                                            borderRadius:
                                            BorderRadius.circular(12),
                                          ),
                                          child: Center(
                                            child: Text(
                                              _getEmojiForName(item.name),
                                              style:
                                              const TextStyle(fontSize: 24),
                                            ),
                                          ),
                                        ),
                                        const SizedBox(width: 12),
                                        Expanded(
                                          child: Column(
                                            crossAxisAlignment:
                                            CrossAxisAlignment.start,
                                            children: [
                                              Text(
                                                item.name,
                                                style: TextStyle(
                                                  fontSize: 14.5,
                                                  fontWeight: FontWeight.w700,
                                                  color: AppColors.textPrimary,
                                                  decoration: item.isBought
                                                      ? TextDecoration
                                                      .lineThrough
                                                      : null,
                                                ),
                                              ),
                                              const SizedBox(height: 2),
                                              Text(
                                                item.isBought &&
                                                    item.boughtByUserName !=
                                                        null
                                                    ? '${item.formattedQuantity} • Bought by ${item.boughtByUserName}'
                                                    : item.formattedQuantity,
                                                style: TextStyle(
                                                  fontSize: 12.5,
                                                  fontWeight: item.isBought
                                                      ? FontWeight.w600
                                                      : FontWeight.normal,
                                                  color: item.isBought
                                                      ? AppColors.primary
                                                      : AppColors.textSecondary,
                                                ),
                                              ),
                                            ],
                                          ),
                                        ),
                                        PopupMenuButton<String>(
                                          icon: const Icon(
                                            Icons.dehaze_rounded,
                                            color: AppColors.textHint,
                                            size: 20,
                                          ),
                                          onSelected: (value) {
                                            if (value == 'delete') {
                                              _repository
                                                  .deleteShoppingItem(item.id);
                                            }
                                          },
                                          itemBuilder: (context) => const [
                                            PopupMenuItem(
                                              value: 'delete',
                                              child: Text('Remove Item'),
                                            ),
                                          ],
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
                      const SizedBox(height: 12),

                      // Move Purchased Items to Inventory Button
                      PrimaryButton(
                        text: 'Move Purchased to Inventory',
                        onPressed: () async {
                          final count =
                          await _repository.moveBoughtItemsToInventory();
                          if (!context.mounted) return;
                          ScaffoldMessenger.of(context).showSnackBar(
                            SnackBar(
                              content: Text(
                                count > 0
                                    ? '$count purchased item(s) moved to your Fridge Inventory!'
                                    : 'Check off purchased items first to move them to Inventory.',
                              ),
                              backgroundColor: AppColors.primary,
                            ),
                          );
                        },
                      ),
                    ],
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