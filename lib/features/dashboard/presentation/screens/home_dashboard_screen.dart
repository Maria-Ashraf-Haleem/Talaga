import 'dart:async';
import 'package:flutter/material.dart';
import '../../../../app/router.dart';
import '../../../../app/theme/app_colors.dart';
import '../../../../core/services/notification_service.dart';
import '../../../auth/data/auth_repository.dart';
import '../../../shopping/data/shopping_repository.dart';
import '../../../shopping/domain/models/shopping_item.dart';
import '../../../shopping/presentation/widgets/add_shopping_item_sheet.dart';

class HomeDashboardScreen extends StatefulWidget {
  final ValueChanged<int>? onSwitchTab;
  final VoidCallback? onAddItemTap;

  const HomeDashboardScreen({
    super.key,
    this.onSwitchTab,
    this.onAddItemTap,
  });

  @override
  State<HomeDashboardScreen> createState() => _HomeDashboardScreenState();
}

class _HomeDashboardScreenState extends State<HomeDashboardScreen> {
  final ShoppingRepository _shoppingRepo = ShoppingRepository();
  StreamSubscription<Map<String, String>>? _alertSub;

  @override
  void initState() {
    super.initState();
    // Show floating banner with sound whenever a family member buys an item
    _alertSub = NotificationService.instance.inAppAlertStream.listen((alert) {
      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          behavior: SnackBarBehavior.floating,
          margin: const EdgeInsets.all(16),
          backgroundColor: AppColors.primary,
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(14),
          ),
          content: Row(
            children: [
              const Icon(
                Icons.notifications_active_rounded,
                color: Colors.white,
              ),
              const SizedBox(width: 12),
              Expanded(
                child: Column(
                  mainAxisSize: MainAxisSize.min,
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      alert['title'] ?? 'New Update',
                      style: const TextStyle(
                        fontWeight: FontWeight.w800,
                        color: Colors.white,
                      ),
                    ),
                    Text(
                      alert['body'] ?? '',
                      style: const TextStyle(
                        fontSize: 12.5,
                        color: Colors.white,
                      ),
                    ),
                  ],
                ),
              ),
            ],
          ),
          action: SnackBarAction(
            label: 'VIEW',
            textColor: Colors.white,
            onPressed: () {
              _shoppingRepo.markAllNotificationsAsRead();
              widget.onSwitchTab?.call(3);
            },
          ),
        ),
      );
    });
  }

  @override
  void dispose() {
    _alertSub?.cancel();
    super.dispose();
  }

  void _openQuickAddShoppingModal() {
    showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      backgroundColor: Colors.white,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(22)),
      ),
      builder: (_) => AddShoppingItemSheet(
        onItemAdded: (item) => _shoppingRepo.addShoppingItem(item),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final userName = AuthRepository.instance.currentUserName ??
        AuthRepository.instance.currentUser?.displayName ??
        'Member';

    return Scaffold(
      backgroundColor: AppColors.scaffoldBg,
      body: SafeArea(
        child: SingleChildScrollView(
          padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 16),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              // 1. Top Header with Unread Notification Badge (1, 2, 3...)
              Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      const Text(
                        'Welcome back,',
                        style: TextStyle(
                          fontSize: 13.5,
                          fontWeight: FontWeight.w500,
                          color: AppColors.textSecondary,
                        ),
                      ),
                      const SizedBox(height: 2),
                      Row(
                        children: [
                          Text(
                            userName,
                            style: const TextStyle(
                              fontSize: 22,
                              fontWeight: FontWeight.w800,
                              color: AppColors.textPrimary,
                            ),
                          ),
                          const SizedBox(width: 6),
                          const Text('👋', style: TextStyle(fontSize: 20)),
                        ],
                      ),
                    ],
                  ),

                  // Notification Bell with Red Unread Counter Badge
                  StreamBuilder<int>(
                    stream: _shoppingRepo.getUnreadNotificationsCountStream(),
                    builder: (context, snapshot) {
                      final unreadCount = snapshot.data ?? 0;
                      return InkWell(
                        onTap: () {
                          _shoppingRepo.markAllNotificationsAsRead();
                          widget.onSwitchTab?.call(3);
                        },
                        borderRadius: BorderRadius.circular(24),
                        child: Stack(
                          clipBehavior: Clip.none,
                          children: [
                            Container(
                              width: 44,
                              height: 44,
                              decoration: BoxDecoration(
                                color: Colors.white,
                                shape: BoxShape.circle,
                                border: Border.all(color: AppColors.border),
                              ),
                              child: Icon(
                                unreadCount > 0
                                    ? Icons.notifications_active_rounded
                                    : Icons.notifications_none_rounded,
                                color: unreadCount > 0
                                    ? AppColors.primary
                                    : AppColors.textPrimary,
                                size: 22,
                              ),
                            ),
                            if (unreadCount > 0)
                              Positioned(
                                right: -2,
                                top: -2,
                                child: Container(
                                  padding: const EdgeInsets.symmetric(
                                    horizontal: 6,
                                    vertical: 2,
                                  ),
                                  decoration: BoxDecoration(
                                    color: const Color(0xFFDC2626),
                                    borderRadius: BorderRadius.circular(12),
                                    border: Border.all(
                                      color: Colors.white,
                                      width: 2,
                                    ),
                                  ),
                                  child: Text(
                                    unreadCount > 9 ? '9+' : '$unreadCount',
                                    style: const TextStyle(
                                      color: Colors.white,
                                      fontSize: 10.5,
                                      fontWeight: FontWeight.w800,
                                    ),
                                  ),
                                ),
                              ),
                          ],
                        ),
                      );
                    },
                  ),
                ],
              ),

              const SizedBox(height: 18),

              // 2. Compact 4-Stat Overview Row
              Row(
                children: [
                  Expanded(
                    child: _CompactStatCard(
                      title: 'In Fridge',
                      count: '24',
                      color: AppColors.primary,
                      bgColor: const Color(0xFFF3F8F5),
                      icon: Icons.kitchen_rounded,
                      onTap: () => widget.onSwitchTab?.call(1),
                    ),
                  ),
                  const SizedBox(width: 10),
                  Expanded(
                    child: _CompactStatCard(
                      title: 'Low Stock',
                      count: '5',
                      color: const Color(0xFFD97706),
                      bgColor: const Color(0xFFFFFBEB),
                      icon: Icons.warning_amber_rounded,
                      onTap: () => widget.onSwitchTab?.call(3),
                    ),
                  ),
                  const SizedBox(width: 10),
                  Expanded(
                    child: _CompactStatCard(
                      title: 'Expiring',
                      count: '3',
                      color: const Color(0xFFEA580C),
                      bgColor: const Color(0xFFFFF7ED),
                      icon: Icons.schedule_rounded,
                      onTap: () => widget.onSwitchTab?.call(3),
                    ),
                  ),
                  const SizedBox(width: 10),
                  Expanded(
                    child: _CompactStatCard(
                      title: 'Expired',
                      count: '1',
                      color: const Color(0xFFDC2626),
                      bgColor: const Color(0xFFFEF2F2),
                      icon: Icons.error_outline_rounded,
                      onTap: () => widget.onSwitchTab?.call(3),
                    ),
                  ),
                ],
              ),

              const SizedBox(height: 16),

              // 3. Quick Action Buttons Row
              Row(
                children: [
                  Expanded(
                    child: _QuickActionButton(
                      icon: Icons.add_box_rounded,
                      label: 'Add to Fridge',
                      isPrimary: true,
                      onTap: () {
                        if (widget.onAddItemTap != null) {
                          widget.onAddItemTap!();
                        } else {
                          Navigator.pushNamed(
                            context,
                            AppRouter.addEditProduct,
                          );
                        }
                      },
                    ),
                  ),
                  const SizedBox(width: 10),
                  Expanded(
                    child: _QuickActionButton(
                      icon: Icons.add_shopping_cart_rounded,
                      label: 'Add Shopping Item',
                      isPrimary: false,
                      onTap: _openQuickAddShoppingModal,
                    ),
                  ),
                  const SizedBox(width: 10),
                  _QuickIconButton(
                    icon: Icons.group_add_rounded,
                    tooltip: 'Invite Family',
                    onTap: () =>
                        Navigator.pushNamed(context, AppRouter.inviteMembers),
                  ),
                ],
              ),

              const SizedBox(height: 22),

              // 4. Interactive Shopping List Preview Section (Check items right from Home!)
              Container(
                padding: const EdgeInsets.all(16),
                decoration: BoxDecoration(
                  color: Colors.white,
                  borderRadius: BorderRadius.circular(20),
                ),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Row(
                      mainAxisAlignment: MainAxisAlignment.spaceBetween,
                      children: [
                        Row(
                          children: const [
                            Icon(
                              Icons.shopping_cart_outlined,
                              color: AppColors.primary,
                              size: 20,
                            ),
                            SizedBox(width: 8),
                            Text(
                              'Shopping List To-Buy',
                              style: TextStyle(
                                fontSize: 15.5,
                                fontWeight: FontWeight.w800,
                                color: AppColors.textPrimary,
                              ),
                            ),
                          ],
                        ),
                        TextButton(
                          onPressed: () => widget.onSwitchTab?.call(2),
                          child: const Text(
                            'See All',
                            style: TextStyle(
                              fontSize: 13,
                              fontWeight: FontWeight.w700,
                              color: AppColors.primary,
                            ),
                          ),
                        ),
                      ],
                    ),
                    const SizedBox(height: 6),
                    StreamBuilder<List<ShoppingItem>>(
                      stream: _shoppingRepo.getShoppingListStream(),
                      builder: (context, snapshot) {
                        final allItems = snapshot.data ?? [];
                        final unbought =
                        allItems.where((e) => !e.isBought).take(3).toList();

                        if (unbought.isEmpty) {
                          return const Padding(
                            padding: EdgeInsets.symmetric(vertical: 12),
                            child: Text(
                              'All shopping items are bought! 🎉',
                              style: TextStyle(color: AppColors.textSecondary),
                            ),
                          );
                        }

                        return Column(
                          children: unbought.map((item) {
                            return InkWell(
                              onTap: () =>
                                  _shoppingRepo.toggleItemBoughtStatus(item),
                              child: Padding(
                                padding:
                                const EdgeInsets.symmetric(vertical: 8),
                                child: Row(
                                  children: [
                                    Container(
                                      width: 20,
                                      height: 20,
                                      decoration: BoxDecoration(
                                        borderRadius: BorderRadius.circular(6),
                                        border: Border.all(
                                          color: AppColors.textHint,
                                          width: 1.5,
                                        ),
                                      ),
                                    ),
                                    const SizedBox(width: 12),
                                    Expanded(
                                      child: Text(
                                        item.name,
                                        style: const TextStyle(
                                          fontSize: 14,
                                          fontWeight: FontWeight.w600,
                                          color: AppColors.textPrimary,
                                        ),
                                      ),
                                    ),
                                    Container(
                                      padding: const EdgeInsets.symmetric(
                                        horizontal: 10,
                                        vertical: 4,
                                      ),
                                      decoration: BoxDecoration(
                                        color: AppColors.scaffoldBg,
                                        borderRadius: BorderRadius.circular(10),
                                      ),
                                      child: Text(
                                        item.formattedQuantity,
                                        style: const TextStyle(
                                          fontSize: 12,
                                          fontWeight: FontWeight.w600,
                                          color: AppColors.textSecondary,
                                        ),
                                      ),
                                    ),
                                  ],
                                ),
                              ),
                            );
                          }).toList(),
                        );
                      },
                    ),
                  ],
                ),
              ),

              const SizedBox(height: 16),

              // 5. Expiring Soon Section (Use It Soon!)
              Container(
                padding: const EdgeInsets.all(16),
                decoration: BoxDecoration(
                  color: Colors.white,
                  borderRadius: BorderRadius.circular(20),
                ),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Row(
                      mainAxisAlignment: MainAxisAlignment.spaceBetween,
                      children: [
                        Row(
                          children: const [
                            Icon(
                              Icons.local_fire_department_rounded,
                              color: Color(0xFFEA580C),
                              size: 20,
                            ),
                            SizedBox(width: 8),
                            Text(
                              'Use Soon (Expiring)',
                              style: TextStyle(
                                fontSize: 15.5,
                                fontWeight: FontWeight.w800,
                                color: AppColors.textPrimary,
                              ),
                            ),
                          ],
                        ),
                        TextButton(
                          onPressed: () => widget.onSwitchTab?.call(1),
                          child: const Text(
                            'Open Fridge',
                            style: TextStyle(
                              fontSize: 13,
                              fontWeight: FontWeight.w700,
                              color: AppColors.primary,
                            ),
                          ),
                        ),
                      ],
                    ),
                    const SizedBox(height: 8),
                    const _ExpiringPreviewTile(
                      emoji: '🥬',
                      name: 'Lettuce',
                      quantity: '1 piece',
                      StatusText: 'Expires in 2 days',
                      statusColor: Color(0xFFDC2626),
                    ),
                    const Divider(color: AppColors.divider, height: 18),
                    const _ExpiringPreviewTile(
                      emoji: '🥛',
                      name: 'Milk',
                      quantity: '1 liter',
                      StatusText: 'Expires in 3 days',
                      statusColor: Color(0xFFEA580C),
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

class _CompactStatCard extends StatelessWidget {
  final String title;
  final String count;
  final Color color;
  final Color bgColor;
  final IconData icon;
  final VoidCallback onTap;

  const _CompactStatCard({
    required this.title,
    required this.count,
    required this.color,
    required this.bgColor,
    required this.icon,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    return InkWell(
      onTap: onTap,
      borderRadius: BorderRadius.circular(16),
      child: Container(
        padding: const EdgeInsets.symmetric(vertical: 14, horizontal: 10),
        decoration: BoxDecoration(
          color: Colors.white,
          borderRadius: BorderRadius.circular(16),
          border: Border.all(color: color.withValues(alpha: 0.2)),
        ),
        child: Column(
          children: [
            Container(
              width: 34,
              height: 34,
              decoration: BoxDecoration(
                color: bgColor,
                borderRadius: BorderRadius.circular(10),
              ),
              child: Icon(icon, color: color, size: 19),
            ),
            const SizedBox(height: 8),
            Text(
              count,
              style: TextStyle(
                fontSize: 20,
                fontWeight: FontWeight.w800,
                color: color,
              ),
            ),
            const SizedBox(height: 2),
            Text(
              title,
              maxLines: 1,
              overflow: TextOverflow.ellipsis,
              style: const TextStyle(
                fontSize: 11.5,
                fontWeight: FontWeight.w600,
                color: AppColors.textSecondary,
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _QuickActionButton extends StatelessWidget {
  final IconData icon;
  final String label;
  final bool isPrimary;
  final VoidCallback onTap;

  const _QuickActionButton({
    required this.icon,
    required this.label,
    required this.isPrimary,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    return InkWell(
      onTap: onTap,
      borderRadius: BorderRadius.circular(14),
      child: Container(
        height: 46,
        decoration: BoxDecoration(
          color: isPrimary ? AppColors.primary : Colors.white,
          borderRadius: BorderRadius.circular(14),
          border: isPrimary ? null : Border.all(color: AppColors.border),
        ),
        child: Row(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Icon(
              icon,
              size: 18,
              color: isPrimary ? Colors.white : AppColors.primary,
            ),
            const SizedBox(width: 8),
            Text(
              label,
              style: TextStyle(
                fontSize: 13,
                fontWeight: FontWeight.w700,
                color: isPrimary ? Colors.white : AppColors.textPrimary,
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _QuickIconButton extends StatelessWidget {
  final IconData icon;
  final String tooltip;
  final VoidCallback onTap;

  const _QuickIconButton({
    required this.icon,
    required this.tooltip,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    return InkWell(
      onTap: onTap,
      borderRadius: BorderRadius.circular(14),
      child: Container(
        width: 46,
        height: 46,
        decoration: BoxDecoration(
          color: AppColors.softGreenBg,
          borderRadius: BorderRadius.circular(14),
        ),
        child: Icon(icon, color: AppColors.primary, size: 22),
      ),
    );
  }
}

class _ExpiringPreviewTile extends StatelessWidget {
  final String emoji;
  final String name;
  final String quantity;
  final String StatusText;
  final Color statusColor;

  const _ExpiringPreviewTile({
    required this.emoji,
    required this.name,
    required this.quantity,
    required this.StatusText,
    required this.statusColor,
  });

  @override
  Widget build(BuildContext context) {
    return Row(
      children: [
        Container(
          width: 40,
          height: 40,
          decoration: BoxDecoration(
            color: AppColors.scaffoldBg,
            borderRadius: BorderRadius.circular(10),
          ),
          child: Center(
            child: Text(emoji, style: const TextStyle(fontSize: 20)),
          ),
        ),
        const SizedBox(width: 12),
        Expanded(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                name,
                style: const TextStyle(
                  fontSize: 14,
                  fontWeight: FontWeight.w700,
                  color: AppColors.textPrimary,
                ),
              ),
              Text(
                quantity,
                style: const TextStyle(
                  fontSize: 12,
                  color: AppColors.textSecondary,
                ),
              ),
            ],
          ),
        ),
        Container(
          padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
          decoration: BoxDecoration(
            color: statusColor.withValues(alpha: 0.1),
            borderRadius: BorderRadius.circular(10),
          ),
          child: Text(
            StatusText,
            style: TextStyle(
              fontSize: 11.5,
              fontWeight: FontWeight.w700,
              color: statusColor,
            ),
          ),
        ),
      ],
    );
  }
}