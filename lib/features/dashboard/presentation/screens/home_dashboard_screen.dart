import 'dart:async';
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:flutter/material.dart';
import '../../../../app/router.dart';
import '../../../../app/theme/app_colors.dart';
import '../../../../core/services/notification_service.dart';
import '../../../auth/data/auth_repository.dart';
import '../../../inventory/data/product_repository.dart';
import '../../../inventory/domain/models/product_item.dart';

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
  StreamSubscription? _alertSub;

  @override
  void initState() {
    super.initState();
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
              const Icon(Icons.notifications_active_rounded,
                  color: Colors.white),
              const SizedBox(width: 12),
              Expanded(
                child: Column(
                  mainAxisSize: MainAxisSize.min,
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      alert['title'] ?? 'New Sale!',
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
            onPressed: () => widget.onSwitchTab?.call(2),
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

  @override
  Widget build(BuildContext context) {
    final adminName = AuthRepository.instance.currentUserName ?? 'Admin';

    return Scaffold(
      backgroundColor: AppColors.scaffoldBg,
      body: SafeArea(
        child: SingleChildScrollView(
          padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 16),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              // 1. Header + Unread Notification Bell
              Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      const Text(
                        'Admin Dashboard',
                        style: TextStyle(
                          fontSize: 13.5,
                          fontWeight: FontWeight.w500,
                          color: AppColors.textSecondary,
                        ),
                      ),
                      const SizedBox(height: 2),
                      Text(
                        'Hello, $adminName 👋',
                        style: const TextStyle(
                          fontSize: 22,
                          fontWeight: FontWeight.w800,
                          color: AppColors.textPrimary,
                        ),
                      ),
                    ],
                  ),
                  StreamBuilder<QuerySnapshot>(
                    stream: FirebaseFirestore.instance
                        .collection('notifications')
                        .where('isRead', isEqualTo: false)
                        .snapshots(),
                    builder: (context, snapshot) {
                      final unread = snapshot.data?.docs.length ?? 0;
                      return InkWell(
                        onTap: () => widget.onSwitchTab?.call(2),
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
                                unread > 0
                                    ? Icons.notifications_active_rounded
                                    : Icons.notifications_none_rounded,
                                color: unread > 0
                                    ? AppColors.primary
                                    : AppColors.textPrimary,
                                size: 22,
                              ),
                            ),
                            if (unread > 0)
                              Positioned(
                                right: -2,
                                top: -2,
                                child: Container(
                                  padding: const EdgeInsets.symmetric(
                                    horizontal: 6,
                                    vertical: 2,
                                  ),
                                  decoration: BoxDecoration(
                                    color: AppColors.danger,
                                    borderRadius: BorderRadius.circular(12),
                                    border: Border.all(
                                      color: Colors.white,
                                      width: 2,
                                    ),
                                  ),
                                  child: Text(
                                    unread > 9 ? '9+' : '$unread',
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

              // 2. Live Revenue & Orders Row
              StreamBuilder<QuerySnapshot>(
                stream:
                FirebaseFirestore.instance.collection('orders').snapshots(),
                builder: (context, orderSnap) {
                  final orders = orderSnap.data?.docs ?? [];
                  double totalRevenue = 0;
                  for (final doc in orders) {
                    final data = doc.data() as Map<String, dynamic>;
                    if (data['totalPrice'] is num) {
                      totalRevenue += (data['totalPrice'] as num).toDouble();
                    }
                  }

                  return Row(
                    children: [
                      Expanded(
                        child: _AdminStatCard(
                          title: 'Total Revenue',
                          value: '${totalRevenue.toStringAsFixed(0)} EGP',
                          color: AppColors.primary,
                          bgColor: const Color(0xFFF3F8F5),
                          icon: Icons.payments_rounded,
                          onTap: () => widget.onSwitchTab?.call(2),
                        ),
                      ),
                      const SizedBox(width: 12),
                      Expanded(
                        child: _AdminStatCard(
                          title: 'Total Orders',
                          value: '${orders.length}',
                          color: const Color(0xFF1D4ED8),
                          bgColor: const Color(0xFFEFF6FF),
                          icon: Icons.receipt_long_rounded,
                          onTap: () => widget.onSwitchTab?.call(2),
                        ),
                      ),
                    ],
                  );
                },
              ),

              const SizedBox(height: 12),

              // 3. Live Products & Low Stock Row
              StreamBuilder<List<ProductItem>>(
                stream: ProductRepository.instance.getProductsStream(),
                builder: (context, prodSnap) {
                  final products = prodSnap.data ?? [];
                  final lowStockCount = products
                      .where((p) => p.stockCount <= p.minStockCount)
                      .length;

                  return Row(
                    children: [
                      Expanded(
                        child: _AdminStatCard(
                          title: 'Products',
                          value: '${products.length}',
                          color: const Color(0xFF0F766E),
                          bgColor: const Color(0xFFF0FDFA),
                          icon: Icons.inventory_2_rounded,
                          onTap: () => widget.onSwitchTab?.call(1),
                        ),
                      ),
                      const SizedBox(width: 12),
                      Expanded(
                        child: _AdminStatCard(
                          title: 'Low Stock',
                          value: '$lowStockCount',
                          color: const Color(0xFFD97706),
                          bgColor: const Color(0xFFFFFBEB),
                          icon: Icons.warning_amber_rounded,
                          onTap: () => widget.onSwitchTab?.call(1),
                        ),
                      ),
                    ],
                  );
                },
              ),

              const SizedBox(height: 16),

              // 4. Quick Actions Row
              Row(
                children: [
                  Expanded(
                    child: ElevatedButton.icon(
                      onPressed: () {
                        if (widget.onAddItemTap != null) {
                          widget.onAddItemTap!();
                        } else {
                          Navigator.pushNamed(
                              context, AppRouter.addEditProduct);
                        }
                      },
                      style: ElevatedButton.styleFrom(
                        backgroundColor: AppColors.primary,
                        foregroundColor: Colors.white,
                        padding: const EdgeInsets.symmetric(vertical: 14),
                        shape: RoundedRectangleBorder(
                          borderRadius: BorderRadius.circular(14),
                        ),
                      ),
                      icon: const Icon(Icons.add_box_rounded, size: 19),
                      label: const Text(
                        'Add Product',
                        style: TextStyle(fontWeight: FontWeight.w700),
                      ),
                    ),
                  ),
                  const SizedBox(width: 10),
                  Expanded(
                    child: OutlinedButton.icon(
                      onPressed: () => widget.onSwitchTab?.call(3),
                      style: OutlinedButton.styleFrom(
                        foregroundColor: AppColors.primary,
                        side: const BorderSide(color: AppColors.primary),
                        padding: const EdgeInsets.symmetric(vertical: 14),
                        shape: RoundedRectangleBorder(
                          borderRadius: BorderRadius.circular(14),
                        ),
                      ),
                      icon: const Icon(Icons.people_alt_outlined, size: 19),
                      label: const Text(
                        'Manage Users',
                        style: TextStyle(fontWeight: FontWeight.w700),
                      ),
                    ),
                  ),
                ],
              ),

              const SizedBox(height: 20),

              // 5. Recent Sales Feed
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
                        const Text(
                          'Recent Sales',
                          style: TextStyle(
                            fontSize: 16,
                            fontWeight: FontWeight.w800,
                            color: AppColors.textPrimary,
                          ),
                        ),
                        TextButton(
                          onPressed: () => widget.onSwitchTab?.call(2),
                          child: const Text(
                            'See All',
                            style: TextStyle(
                              fontWeight: FontWeight.w700,
                              color: AppColors.primary,
                            ),
                          ),
                        ),
                      ],
                    ),
                    const SizedBox(height: 6),
                    StreamBuilder<QuerySnapshot>(
                      stream: FirebaseFirestore.instance
                          .collection('orders')
                          .snapshots(),
                      builder: (context, snapshot) {
                        final docs = snapshot.data?.docs ?? [];
                        if (docs.isEmpty) {
                          return const Padding(
                            padding: EdgeInsets.symmetric(vertical: 14),
                            child: Text(
                              'No sales recorded yet.',
                              style: TextStyle(color: AppColors.textSecondary),
                            ),
                          );
                        }

                        final sorted = List<QueryDocumentSnapshot>.from(docs)
                          ..sort((a, b) {
                            final tA = (a.data()
                            as Map<String, dynamic>)['createdAt']
                            as Timestamp?;
                            final tB = (b.data()
                            as Map<String, dynamic>)['createdAt']
                            as Timestamp?;
                            if (tA == null || tB == null) return 0;
                            return tB.compareTo(tA);
                          });

                        return Column(
                          children: sorted.take(5).map((doc) {
                            final data = doc.data() as Map<String, dynamic>;
                            final customer = data['customerName'] ?? 'Customer';
                            final prod = data['productName'] ?? 'Item';
                            final qty = data['quantity'] ?? 1;
                            final total = (data['totalPrice'] is num)
                                ? (data['totalPrice'] as num).toStringAsFixed(0)
                                : '0';
                            final method = data['paymentMethod'] ?? 'Cash';

                            return Padding(
                              padding: const EdgeInsets.symmetric(vertical: 8),
                              child: Row(
                                children: [
                                  const CircleAvatar(
                                    radius: 18,
                                    backgroundColor: AppColors.softGreenBg,
                                    child: Icon(
                                      Icons.shopping_bag_rounded,
                                      size: 18,
                                      color: AppColors.primary,
                                    ),
                                  ),
                                  const SizedBox(width: 12),
                                  Expanded(
                                    child: Column(
                                      crossAxisAlignment:
                                      CrossAxisAlignment.start,
                                      children: [
                                        Text(
                                          '$customer bought ${qty}x $prod',
                                          style: const TextStyle(
                                            fontSize: 13.5,
                                            fontWeight: FontWeight.w700,
                                            color: AppColors.textPrimary,
                                          ),
                                        ),
                                        Text(
                                          'Paid via $method',
                                          style: const TextStyle(
                                            fontSize: 12,
                                            color: AppColors.textSecondary,
                                          ),
                                        ),
                                      ],
                                    ),
                                  ),
                                  Text(
                                    '+$total EGP',
                                    style: const TextStyle(
                                      fontSize: 14,
                                      fontWeight: FontWeight.w800,
                                      color: AppColors.primary,
                                    ),
                                  ),
                                ],
                              ),
                            );
                          }).toList(),
                        );
                      },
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

class _AdminStatCard extends StatelessWidget {
  final String title;
  final String value;
  final Color color;
  final Color bgColor;
  final IconData icon;
  final VoidCallback onTap;

  const _AdminStatCard({
    required this.title,
    required this.value,
    required this.color,
    required this.bgColor,
    required this.icon,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    return InkWell(
      onTap: onTap,
      borderRadius: BorderRadius.circular(18),
      child: Container(
        padding: const EdgeInsets.all(14),
        decoration: BoxDecoration(
          color: Colors.white,
          borderRadius: BorderRadius.circular(18),
          border: Border.all(color: color.withValues(alpha: 0.2)),
        ),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                Text(
                  title,
                  style: const TextStyle(
                    fontSize: 12.5,
                    fontWeight: FontWeight.w600,
                    color: AppColors.textSecondary,
                  ),
                ),
                Container(
                  width: 32,
                  height: 32,
                  decoration: BoxDecoration(
                    color: bgColor,
                    borderRadius: BorderRadius.circular(10),
                  ),
                  child: Icon(icon, color: color, size: 18),
                ),
              ],
            ),
            const SizedBox(height: 10),
            Text(
              value,
              style: TextStyle(
                fontSize: 22,
                fontWeight: FontWeight.w800,
                color: color,
              ),
            ),
          ],
        ),
      ),
    );
  }
}