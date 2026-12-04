import 'dart:math';
import 'package:cloud_firestore/cloud_firestore.dart';
import '../../auth/data/auth_repository.dart';
import '../domain/models/product_item.dart';

class ProductRepository {
  static final ProductRepository instance = ProductRepository._internal();
  ProductRepository._internal();

  final FirebaseFirestore _firestore = FirebaseFirestore.instance;

  /// 1. Stream all fridge products in real-time
  Stream<List<ProductItem>> getProductsStream() {
    return _firestore.collection('products').snapshots().map((snapshot) {
      return snapshot.docs
          .map((doc) => ProductItem.fromMap(doc.data(), doc.id))
          .toList();
    });
  }

  /// 2. Seed initial products if database is empty
  Future<void> seedDefaultProductsIfNeeded() async {
    final snapshot = await _firestore.collection('products').limit(1).get();
    if (snapshot.docs.isNotEmpty) return;

    final batch = _firestore.batch();
    for (final item in dummyInventoryItems) {
      final docRef = _firestore.collection('products').doc();
      final data = item.toMap();
      data['id'] = docRef.id;
      batch.set(docRef, data);
    }
    await batch.commit();
  }

  /// 3. Admin: Add new product
  Future<void> addProduct(ProductItem product) async {
    final docRef = _firestore.collection('products').doc();
    final data = product.toMap();
    data['id'] = docRef.id;
    data['createdAt'] = FieldValue.serverTimestamp();
    await docRef.set(data);
  }

  /// 4. Admin: Update existing product
  Future<void> updateProduct(ProductItem product) async {
    final data = product.toMap();
    data['updatedAt'] = FieldValue.serverTimestamp();
    await _firestore.collection('products').doc(product.id).update(data);
  }

  /// 5. Admin: Delete product
  Future<void> deleteProduct(String productId) async {
    await _firestore.collection('products').doc(productId).delete();
  }

  /// 6. Customer: Buy product with Payment Method & return Order Pickup Code
  Future<String> purchaseProduct({
    required ProductItem product,
    required int buyQuantity,
    required String paymentMethod,
  }) async {
    final currentStock = product.stockCount;
    if (buyQuantity <= 0 || buyQuantity > currentStock) {
      throw Exception('Not enough stock available.');
    }

    final newStock = currentStock - buyQuantity;
    final totalPrice = product.price * buyQuantity;
    final customerId = AuthRepository.instance.currentUserId ?? 'guest';
    final customerName = AuthRepository.instance.currentUserName ?? 'Customer';
    final orderCode = 'TLG-${1000 + Random().nextInt(9000)}';

    final batch = _firestore.batch();

    // A) Decrement stock in 'products'
    final productRef = _firestore.collection('products').doc(product.id);
    batch.update(productRef, {
      'quantity': newStock.toString(),
      'updatedAt': FieldValue.serverTimestamp(),
    });

    // B) Record order in 'orders'
    final orderRef = _firestore.collection('orders').doc();
    batch.set(orderRef, {
      'id': orderRef.id,
      'orderCode': orderCode,
      'customerId': customerId,
      'customerName': customerName,
      'productId': product.id,
      'productName': product.name,
      'productEmoji': product.emoji,
      'quantity': buyQuantity,
      'unit': product.unit,
      'unitPrice': product.price,
      'totalPrice': totalPrice,
      'paymentMethod': paymentMethod,
      'createdAt': FieldValue.serverTimestamp(),
    });

    // C) Send Sale Notification to Admin
    final notifRef = _firestore.collection('notifications').doc();
    batch.set(notifRef, {
      'id': notifRef.id,
      'type': 'sale',
      'orderCode': orderCode,
      'senderId': customerId,
      'senderName': customerName,
      'actionText': ' bought ',
      'itemName': '${buyQuantity}x ${product.name}',
      'suffixText': ' (${totalPrice.toStringAsFixed(0)} EGP • $paymentMethod)',
      'title': 'New Sale! 💰',
      'body':
      '$customerName bought ${buyQuantity}x ${product.name} (${totalPrice.toStringAsFixed(0)} EGP via $paymentMethod)',
      'isRead': false,
      'createdAt': FieldValue.serverTimestamp(),
    });

    // D) Low Stock Alert to Admin
    if (newStock <= product.minStockCount) {
      final lowStockRef = _firestore.collection('notifications').doc();
      batch.set(lowStockRef, {
        'id': lowStockRef.id,
        'type': 'low_stock',
        'senderId': 'system',
        'senderName': 'System',
        'actionText': ' alert: ',
        'itemName': product.name,
        'suffixText': ' is low ($newStock left)',
        'title': 'Low Stock Alert ⚠️',
        'body':
        '${product.name} has only $newStock ${product.unit} left in the fridge!',
        'isRead': false,
        'createdAt': FieldValue.serverTimestamp(),
      });
    }

    await batch.commit();
    return orderCode;
  }

  /// 7. Stream current customer's past orders
  Stream<QuerySnapshot> getCustomerOrdersStream() {
    final uid = AuthRepository.instance.currentUserId ?? '';
    return _firestore
        .collection('orders')
        .where('customerId', isEqualTo: uid)
        .snapshots();
  }
}