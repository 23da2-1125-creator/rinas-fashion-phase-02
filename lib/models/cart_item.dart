import 'product.dart';

class CartItem {
  final Product product;
  final String size;
  final int colorIndex;
  int quantity;

  CartItem({required this.product, this.size = 'M', this.colorIndex = 0, this.quantity = 1});

  double get total => product.price * quantity;
}
