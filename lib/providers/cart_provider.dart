import 'package:flutter/material.dart';
import '../models/cart_item.dart';
import '../models/product.dart';

class CartProvider extends ChangeNotifier {
  final List<CartItem> _items = [];
  List<CartItem> get items => List.unmodifiable(_items);
  int get count => _items.fold(0, (value, item) => value + item.quantity);
  double get subtotal => _items.fold(0, (value, item) => value + item.total);
  double get shipping => _items.isEmpty || subtotal > 15000 ? 0 : 350;
  double get discount => subtotal > 10000 ? 150 : 0;
  double get total => subtotal + shipping - discount;

  void add(Product product, {String size = 'M', int colorIndex = 0, int quantity = 1}) {
    final index = _items.indexWhere((item) => item.product.id == product.id && item.size == size && item.colorIndex == colorIndex);
    if (index >= 0) {
      _items[index].quantity += quantity;
    } else {
      _items.add(CartItem(product: product, size: size, colorIndex: colorIndex, quantity: quantity));
    }
    notifyListeners();
  }

  void increase(CartItem item) {
    item.quantity++;
    notifyListeners();
  }

  void decrease(CartItem item) {
    if (item.quantity > 1) item.quantity--;
    notifyListeners();
  }

  void remove(CartItem item) {
    _items.remove(item);
    notifyListeners();
  }

  void clear() {
    _items.clear();
    notifyListeners();
  }
}
