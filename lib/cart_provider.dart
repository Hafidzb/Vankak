import 'dart:convert';

import 'package:flutter/material.dart';

class CartProvider extends ChangeNotifier {
  final List<Map<String, dynamic>> _items = [];

  List<Map<String, dynamic>> get items => _items;

  void addToCart(Map<String, dynamic> product) {
    _items.add(product);
    debugPrint('addToCart called. items count: ${_items.length}');
    try {
      debugPrint(const JsonEncoder.withIndent('  ').convert(product));
    } catch (_) {
      debugPrint('item added: $product');
    }
    notifyListeners();
  }

  void removeFromCart(int index) {
    _items.removeAt(index);
    notifyListeners();
  }

  void clearCart() {
    _items.clear();
    notifyListeners();
  }

  void updateQuantity(int index, int newQty) {
    if (index >= 0 && index < _items.length && newQty > 0) {
      _items[index]['quantity'] = newQty;
      notifyListeners();
    }
  }

  double get totalPrice {
    double total = 0;
    for (var item in _items) {
      final price = (item['price'] is num)
          ? (item['price'] as num).toDouble()
          : double.tryParse(item['price'].toString()) ?? 0;
      total += price;
    }
    return total;
  }
}
