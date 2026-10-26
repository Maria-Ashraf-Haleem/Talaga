import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:flutter/material.dart';
import '../../../../app/theme/app_colors.dart';
import '../../../../app/theme/app_text_styles.dart';
import '../../../shopping/data/shopping_repository.dart';
import '../../../shopping/domain/models/shopping_item.dart';

class AlertsActivityScreen extends StatefulWidget {
  final VoidCallback? onBackToHome;

  const AlertsActivityScreen({
    super.key,
    this.onBackToHome,
  });

  @override
  State<AlertsActivityScreen> createState() => _AlertsActivityScreenState();
}

class _AlertsActivityScreenState extends State<AlertsActivityScreen> {
  final ShoppingRepository _shoppingRepo = ShoppingRepository();
  String _selectedFilter = 'All';

  final List<String> _filters = const [
    'All',
    'Low Stock',
    'Expiring',
    'Expired',
  ];

  final List<_AlertItemData> _allAlerts = [
    const _AlertItemData(
      category: 'Low Stock',
      itemName: 'Milk',
      title: 'Low Stock Alert',
      line1: 'Milk is running low in the fridge',
      line2: 'Only 1 liter left',
      timeAgo: '2 hours ago',
      icon: Icons.warning_amber_rounded,
      accentColor: Color(0xFFF59E0B),
      badgeBgColor: Color(0xFFFFFBEB),
    ),
    const _AlertItemData(
      category: 'Expiring',
      itemName: 'Cheese',
      title: 'Expiring Soon',
      line1: 'Cheese expires in 3 days',
      line2: 'Use before Oct 29, 2026',
      timeAgo: '5 hours ago',
      icon: Icons.event_busy_rounded,
      accentColor: Color(0xFFEA580C),
      badgeBgColor: Color(0xFFFFF7ED),
    ),
    const _AlertItemData(
      category: 'Expired',
      itemName: 'Yogurt',
      title: 'Expired Item',
      line1: 'Yogurt has expired',
      line2: 'Expired on Oct 24, 2026',
      timeAgo: '1 day ago',
      icon: Icons.error_outline_rounded,
      accentColor: Color(0xFFDC2626),
      badgeBgColor: Color(0xFFFEF2F2),
    ),
  ];

  @override
  void initState() {
    super.initState();
    // Automatically clear the unread notification badge when user opens Alerts
    _shoppingRepo.markAllNotificationsAsRead();
  }

  List<_AlertItemData> get _filteredAlerts {
    if (_selectedFilter == 'All') return _allAlerts;
    return _allAlerts
        .where((alert) => alert.category == _selectedFilter)
        .toList();
  }

  String _formatTimeAgo(Timestamp? timestamp) {
    if (timestamp == null) return 'Just now';
    final diff = DateTime.now().difference(timestamp.toDate());
    if (diff.inMinutes < 1) return 'Just now';
    if (diff.inMinutes < 60) return '${diff.inMinutes}m ago';
    if (diff.inHours < 24) return '${diff.inHours}h ago';
    return '${diff.inDays}d ago';
  }

  Future<void> _restockItem(String itemName) async {
    await _shoppingRepo.addShoppingItem(
      ShoppingItem(
        id: '',
        name: itemName,
        quantity: 1,
        unit: 'pack',
      ),
    );
    if (!mounted) return;
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text('$itemName added to Shopping List!'),
        backgroundColor: AppColors.primary,
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppColors.scaffoldBg,
      body: SafeArea(
        child: SingleChildScrollView(
          padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 12),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              // Top AppBar
              Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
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
                      Icons.arrow_back_rounded,
                      size: 20,
                      color: AppColors.textPrimary,
                    ),
                  ),
                  const Text('Alerts & Activity', style: AppTextStyles.h2),
                  TextButton(
                    onPressed: () {
                      _shoppingRepo.markAllNotificationsAsRead();
                      ScaffoldMessenger.of(context).showSnackBar(
                        const SnackBar(
                          content: Text('All notifications marked as read'),
                          backgroundColor: AppColors.primary,
                        ),
                      );
                    },
                    child: const Text(
                      'Mark read',
                      style: TextStyle(
                        fontSize: 12.5,
                        fontWeight: FontWeight.w700,
                        color: AppColors.primary,
                      ),
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 10),

              // Filter Chips
              SizedBox(
                height: 36,
                child: ListView.separated(
                  scrollDirection: Axis.horizontal,
                  itemCount: _filters.length,
                  separatorBuilder: (_, __) => const SizedBox(width: 8),
                  itemBuilder: (context, index) {
                    final filter = _filters[index];
                    final isSelected = _selectedFilter == filter;
                    return GestureDetector(
                      onTap: () {
                        setState(() {
                          _selectedFilter = filter;
                        });
                      },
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
                            filter,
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
              const SizedBox(height: 16),

              // Modernized Alert Cards with "+ Restock" Action Button
              ..._filteredAlerts.map(
                    (alert) => Padding(
                  padding: const EdgeInsets.only(bottom: 12),
                  child: Container(
                    decoration: BoxDecoration(
                      color: Colors.white,
                      borderRadius: BorderRadius.circular(18),
                      border: Border(
                        left: BorderSide(color: alert.accentColor, width: 5),
                      ),
                      boxShadow: [
                        BoxShadow(
                          color: Colors.black.withValues(alpha: 0.03),
                          blurRadius: 8,
                          offset: const Offset(0, 2),
                        ),
                      ],
                    ),
                    padding: const EdgeInsets.all(14),
                    child: Row(
                      crossAxisAlignment: CrossAxisAlignment.center,
                      children: [
                        Container(
                          width: 44,
                          height: 44,
                          decoration: BoxDecoration(
                            color: alert.badgeBgColor,
                            borderRadius: BorderRadius.circular(12),
                          ),
                          child: Icon(
                            alert.icon,
                            color: alert.accentColor,
                            size: 24,
                          ),
                        ),
                        const SizedBox(width: 14),
                        Expanded(
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Row(
                                children: [
                                  Text(
                                    alert.title,
                                    style: const TextStyle(
                                      fontSize: 14.5,
                                      fontWeight: FontWeight.w800,
                                      color: AppColors.textPrimary,
                                    ),
                                  ),
                                  const SizedBox(width: 8),
                                  Text(
                                    '• ${alert.timeAgo}',
                                    style: const TextStyle(
                                      fontSize: 11.5,
                                      color: AppColors.textHint,
                                    ),
                                  ),
                                ],
                              ),
                              const SizedBox(height: 3),
                              Text(
                                alert.line1,
                                style: const TextStyle(
                                  fontSize: 13,
                                  fontWeight: FontWeight.w600,
                                  color: AppColors.textPrimary,
                                ),
                              ),
                              Text(
                                alert.line2,
                                style: const TextStyle(
                                  fontSize: 12,
                                  color: AppColors.textSecondary,
                                ),
                              ),
                            ],
                          ),
                        ),
                        const SizedBox(width: 8),
                        // Quick Restock Action Button
                        InkWell(
                          onTap: () => _restockItem(alert.itemName),
                          borderRadius: BorderRadius.circular(10),
                          child: Container(
                            padding: const EdgeInsets.symmetric(
                              horizontal: 12,
                              vertical: 8,
                            ),
                            decoration: BoxDecoration(
                              color: AppColors.softGreenBg,
                              borderRadius: BorderRadius.circular(10),
                            ),
                            child: Row(
                              mainAxisSize: MainAxisSize.min,
                              children: const [
                                Icon(
                                  Icons.add_shopping_cart_rounded,
                                  size: 15,
                                  color: AppColors.primary,
                                ),
                                SizedBox(width: 4),
                                Text(
                                  'Restock',
                                  style: TextStyle(
                                    fontSize: 12,
                                    fontWeight: FontWeight.w700,
                                    color: AppColors.primary,
                                  ),
                                ),
                              ],
                            ),
                          ),
                        ),
                      ],
                    ),
                  ),
                ),
              ),

              const SizedBox(height: 12),
              Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: const [
                  Text(
                    'Family Activity Feed',
                    style: TextStyle(
                      fontSize: 16,
                      fontWeight: FontWeight.w800,
                      color: AppColors.textPrimary,
                    ),
                  ),
                  Text(
                    'Real-time updates',
                    style: TextStyle(
                      fontSize: 12,
                      color: AppColors.textSecondary,
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 12),

              // Real-time Family Activity Card
              Container(
                padding: const EdgeInsets.all(14),
                decoration: BoxDecoration(
                  color: Colors.white,
                  borderRadius: BorderRadius.circular(18),
                ),
                child: StreamBuilder<QuerySnapshot>(
                  stream: FirebaseFirestore.instance
                      .collection('notifications')
                      .where(
                    'householdId',
                    isEqualTo: ShoppingRepository.currentHouseholdId,
                  )
                      .snapshots(),
                  builder: (context, snapshot) {
                    final docs = snapshot.data?.docs ?? [];
                    final currentUid = ShoppingRepository.currentUserId;

                    final sortedDocs = List<QueryDocumentSnapshot>.from(docs)
                      ..sort((a, b) {
                        final tA = (a.data()
                        as Map<String, dynamic>)['createdAt'] as Timestamp?;
                        final tB = (b.data()
                        as Map<String, dynamic>)['createdAt'] as Timestamp?;
                        if (tA == null || tB == null) return 0;
                        return tB.compareTo(tA);
                      });

                    if (sortedDocs.isEmpty) {
                      return const Padding(
                        padding: EdgeInsets.all(16),
                        child: Center(
                          child: Text(
                            'No family purchases recorded yet.',
                            style: TextStyle(color: AppColors.textSecondary),
                          ),
                        ),
                      );
                    }

                    return ListView.separated(
                      shrinkWrap: true,
                      physics: const NeverScrollableScrollPhysics(),
                      itemCount: sortedDocs.length,
                      separatorBuilder: (_, __) => const Divider(
                        color: AppColors.divider,
                        height: 20,
                      ),
                      itemBuilder: (context, index) {
                        final data =
                        sortedDocs[index].data() as Map<String, dynamic>;
                        final readBy =
                        List<String>.from(data['readBy'] ?? []);
                        final isUnread = !readBy.contains(currentUid);

                        return _ActivityTile(
                          userName: data['senderName'] ?? 'Member',
                          actionText: data['actionText'] ?? ' bought ',
                          itemName: data['itemName'] ?? 'Item',
                          suffixText: data['suffixText'] ?? '',
                          timeAgo: _formatTimeAgo(
                            data['createdAt'] as Timestamp?,
                          ),
                          avatarColor: const Color(0xFF43A047),
                          avatarIcon: Icons.shopping_bag_rounded,
                          isUnread: isUnread,
                        );
                      },
                    );
                  },
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class _AlertItemData {
  final String category;
  final String itemName;
  final String title;
  final String line1;
  final String line2;
  final String timeAgo;
  final IconData icon;
  final Color accentColor;
  final Color badgeBgColor;

  const _AlertItemData({
    required this.category,
    required this.itemName,
    required this.title,
    required this.line1,
    required this.line2,
    required this.timeAgo,
    required this.icon,
    required this.accentColor,
    required this.badgeBgColor,
  });
}

class _ActivityTile extends StatelessWidget {
  final String userName;
  final String actionText;
  final String itemName;
  final String suffixText;
  final String timeAgo;
  final Color avatarColor;
  final IconData avatarIcon;
  final bool isUnread;

  const _ActivityTile({
    required this.userName,
    required this.actionText,
    required this.itemName,
    required this.suffixText,
    required this.timeAgo,
    required this.avatarColor,
    required this.avatarIcon,
    this.isUnread = false,
  });

  @override
  Widget build(BuildContext context) {
    return Row(
      children: [
        CircleAvatar(
          radius: 20,
          backgroundColor: avatarColor.withValues(alpha: 0.16),
          child: Icon(avatarIcon, color: avatarColor, size: 22),
        ),
        const SizedBox(width: 12),
        Expanded(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              RichText(
                text: TextSpan(
                  style: const TextStyle(
                    fontSize: 13.5,
                    color: AppColors.textPrimary,
                  ),
                  children: [
                    TextSpan(
                      text: userName,
                      style: const TextStyle(fontWeight: FontWeight.w800),
                    ),
                    TextSpan(text: actionText),
                    TextSpan(
                      text: itemName,
                      style: const TextStyle(
                        fontWeight: FontWeight.w800,
                        color: AppColors.primary,
                      ),
                    ),
                    TextSpan(text: suffixText),
                  ],
                ),
              ),
              const SizedBox(height: 3),
              Text(
                timeAgo,
                style: const TextStyle(
                  fontSize: 11.5,
                  color: AppColors.textHint,
                ),
              ),
            ],
          ),
        ),
        if (isUnread)
          Container(
            width: 8,
            height: 8,
            margin: const EdgeInsets.only(right: 6),
            decoration: const BoxDecoration(
              color: Color(0xFFDC2626),
              shape: BoxShape.circle,
            ),
          ),
        const Icon(
          Icons.check_circle_outline_rounded,
          color: AppColors.primary,
          size: 18,
        ),
      ],
    );
  }
}