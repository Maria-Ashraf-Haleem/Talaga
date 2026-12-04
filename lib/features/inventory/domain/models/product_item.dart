import 'package:flutter/material.dart';

class ProductItem {
  final String id;
  final String name;
  final String category;
  final double price;
  final String quantity;
  final String unit;
  final String minQuantity;
  final String expiryText;
  final String expiryDateFormatted;
  final int daysLeft;
  final String notes;
  final String emoji;
  final Color bgColor;

  const ProductItem({
    required this.id,
    required this.name,
    required this.category,
    this.price = 25.0,
    required this.quantity,
    required this.unit,
    required this.minQuantity,
    required this.expiryText,
    required this.expiryDateFormatted,
    required this.daysLeft,
    required this.notes,
    required this.emoji,
    required this.bgColor,
  });

  String get fullQuantity => '$quantity$unit';

  int get stockCount => (double.tryParse(quantity) ?? 0).toInt();

  int get minStockCount =>
      (double.tryParse(minQuantity.split(' ').first) ?? 2).toInt();

  Map<String, dynamic> toMap() {
    return {
      'id': id,
      'name': name,
      'category': category,
      'price': price,
      'quantity': quantity,
      'unit': unit,
      'minQuantity': minQuantity,
      'expiryText': expiryText,
      'expiryDateFormatted': expiryDateFormatted,
      'daysLeft': daysLeft,
      'notes': notes,
      'emoji': emoji,
      'bgColorValue': bgColor.toARGB32(),
    };
  }

  factory ProductItem.fromMap(Map<String, dynamic> map, String docId) {
    return ProductItem(
      id: docId,
      name: map['name'] ?? '',
      category: map['category'] ?? 'Dairy',
      price: (map['price'] is num) ? (map['price'] as num).toDouble() : 25.0,
      quantity: map['quantity']?.toString() ?? '0',
      unit: map['unit'] ?? 'pack',
      minQuantity: map['minQuantity']?.toString() ?? '2',
      expiryText: map['expiryText'] ?? 'Fresh',
      expiryDateFormatted: map['expiryDateFormatted'] ?? '',
      daysLeft: (map['daysLeft'] is num) ? (map['daysLeft'] as num).toInt() : 7,
      notes: map['notes'] ?? '',
      emoji: map['emoji'] ?? '🥛',
      bgColor: Color(map['bgColorValue'] ?? 0xFFE3F2FD),
    );
  }
}

const List<ProductItem> dummyInventoryItems = [
  ProductItem(
    id: '1',
    name: 'Full Cream Milk',
    category: 'Dairy',
    price: 45.0,
    quantity: '15',
    unit: 'liter',
    minQuantity: '3 liter',
    expiryText: 'Expires in 5 days',
    expiryDateFormatted: '2026-12-10',
    daysLeft: 5,
    notes: 'Fresh dairy milk',
    emoji: '🥛',
    bgColor: Color(0xFFE3F2FD),
  ),
  ProductItem(
    id: '2',
    name: 'Natural Yogurt',
    category: 'Dairy',
    price: 15.0,
    quantity: '20',
    unit: 'pack',
    minQuantity: '5 pack',
    expiryText: 'Expires in 7 days',
    expiryDateFormatted: '2026-12-12',
    daysLeft: 7,
    notes: '180g cup',
    emoji: '🥣',
    bgColor: Color(0xFFFFF8E1),
  ),
  ProductItem(
    id: '3',
    name: 'White Cheese',
    category: 'Dairy',
    price: 60.0,
    quantity: '10',
    unit: 'pack',
    minQuantity: '2 pack',
    expiryText: 'Expires in 14 days',
    expiryDateFormatted: '2026-12-19',
    daysLeft: 14,
    notes: '250g pack',
    emoji: '🧀',
    bgColor: Color(0xFFFFF3E0),
  ),
  ProductItem(
    id: '4',
    name: 'Mango Juice',
    category: 'Beverages',
    price: 25.0,
    quantity: '18',
    unit: 'pack',
    minQuantity: '4 pack',
    expiryText: 'Expires in 20 days',
    expiryDateFormatted: '2026-12-25',
    daysLeft: 20,
    notes: 'Chilled 250ml',
    emoji: '🥭',
    bgColor: Color(0xFFFFEBEE),
  ),
];