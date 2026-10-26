import 'package:cloud_firestore/cloud_firestore.dart';
import '../../auth/data/auth_repository.dart';
import '../domain/models/shopping_item.dart';

class ShoppingRepository {
  final FirebaseFirestore _firestore = FirebaseFirestore.instance;

  static String get currentHouseholdId =>
      AuthRepository.instance.currentHouseholdId ?? 'default_home';

  static String get currentUserId =>
      AuthRepository.instance.currentUserId ?? 'unknown_user';

  static String get currentUserName =>
      AuthRepository.instance.currentUserName ?? 'Family Member';

  /// 1. Stream shopping items for the current household in real-time
  Stream<List<ShoppingItem>> getShoppingListStream() {
    return _firestore
        .collection('shopping_items')
        .where('householdId', isEqualTo: currentHouseholdId)
        .snapshots()
        .map((snapshot) {
      return snapshot.docs
          .map((doc) => ShoppingItem.fromMap(doc.data(), doc.id))
          .toList();
    });
  }

  /// 2. Stream unread notifications count for the badge (1, 2, 3...)
  Stream<int> getUnreadNotificationsCountStream() {
    final uid = currentUserId;
    return _firestore
        .collection('notifications')
        .where('householdId', isEqualTo: currentHouseholdId)
        .snapshots()
        .map((snapshot) {
      int unread = 0;
      for (final doc in snapshot.docs) {
        final data = doc.data();
        final senderId = data['senderId'] as String?;
        final readBy = List<String>.from(data['readBy'] ?? []);
        // Count notifications sent by other family members that current user hasn't read yet
        if (senderId != uid && !readBy.contains(uid)) {
          unread++;
        }
      }
      return unread;
    });
  }

  /// 3. Mark all household notifications as read by current user
  Future<void> markAllNotificationsAsRead() async {
    final uid = currentUserId;
    final snapshot = await _firestore
        .collection('notifications')
        .where('householdId', isEqualTo: currentHouseholdId)
        .get();

    final batch = _firestore.batch();
    bool hasUpdates = false;

    for (final doc in snapshot.docs) {
      final data = doc.data();
      final readBy = List<String>.from(data['readBy'] ?? []);
      if (!readBy.contains(uid)) {
        batch.update(doc.reference, {
          'readBy': FieldValue.arrayUnion([uid]),
        });
        hasUpdates = true;
      }
    }

    if (hasUpdates) {
      await batch.commit();
    }
  }

  /// 4. Seed initial items for a newly created household if empty
  Future<void> seedDefaultItemsIfNeeded() async {
    final snapshot = await _firestore
        .collection('shopping_items')
        .where('householdId', isEqualTo: currentHouseholdId)
        .limit(1)
        .get();

    if (snapshot.docs.isNotEmpty) return;

    final defaults = [
      ShoppingItem(
        id: '1',
        name: 'Milk',
        quantity: 2,
        unit: 'liters',
        householdId: currentHouseholdId,
        isBought: false,
      ),
      ShoppingItem(
        id: '2',
        name: 'Bread',
        quantity: 1,
        unit: 'pack',
        householdId: currentHouseholdId,
        isBought: false,
      ),
      ShoppingItem(
        id: '3',
        name: 'Eggs',
        quantity: 12,
        unit: 'pieces',
        householdId: currentHouseholdId,
        isBought: false,
      ),
      ShoppingItem(
        id: '4',
        name: 'Chicken',
        quantity: 1,
        unit: 'kg',
        householdId: currentHouseholdId,
        isBought: false,
      ),
      ShoppingItem(
        id: '5',
        name: 'Tomatoes',
        quantity: 1,
        unit: 'kg',
        householdId: currentHouseholdId,
        isBought: false,
      ),
    ];

    final batch = _firestore.batch();
    for (final item in defaults) {
      final docRef = _firestore.collection('shopping_items').doc();
      batch.set(docRef, item.toMap()..['id'] = docRef.id);
    }
    await batch.commit();
  }

  /// 5. Add a new shopping item
  Future<void> addShoppingItem(ShoppingItem item) async {
    final docRef = _firestore.collection('shopping_items').doc();
    final data = item.toMap();
    data['id'] = docRef.id;
    data['householdId'] = currentHouseholdId;
    await docRef.set(data);
  }

  /// 6. Remove an item from the shopping list
  Future<void> deleteShoppingItem(String itemId) async {
    await _firestore.collection('shopping_items').doc(itemId).delete();
  }

  /// 7. Clear all bought items when moved to inventory
  Future<int> moveBoughtItemsToInventory() async {
    final snapshot = await _firestore
        .collection('shopping_items')
        .where('householdId', isEqualTo: currentHouseholdId)
        .where('isBought', isEqualTo: true)
        .get();

    if (snapshot.docs.isEmpty) return 0;

    final batch = _firestore.batch();
    for (final doc in snapshot.docs) {
      batch.delete(doc.reference);
    }
    await batch.commit();
    return snapshot.docs.length;
  }

  /// 8. Toggle item bought status & send notification to other household members
  Future<void> toggleItemBoughtStatus(ShoppingItem item) async {
    final newStatus = !item.isBought;
    final batch = _firestore.batch();

    final itemRef = _firestore.collection('shopping_items').doc(item.id);
    batch.update(itemRef, {
      'isBought': newStatus,
      'boughtByUserId': newStatus ? currentUserId : null,
      'boughtByUserName': newStatus ? currentUserName : null,
      'updatedAt': FieldValue.serverTimestamp(),
    });

    if (newStatus) {
      final notificationRef = _firestore.collection('notifications').doc();
      batch.set(notificationRef, {
        'id': notificationRef.id,
        'householdId': currentHouseholdId,
        'senderId': currentUserId,
        'senderName': currentUserName,
        'actionText': ' bought ',
        'itemName': item.name,
        'suffixText': ' (${item.formattedQuantity})',
        'title': 'Item Purchased!',
        'body':
        '$currentUserName bought ${item.name} (${item.formattedQuantity})',
        'readBy': [currentUserId],
        'createdAt': FieldValue.serverTimestamp(),
      });
    }

    await batch.commit();
  }
}