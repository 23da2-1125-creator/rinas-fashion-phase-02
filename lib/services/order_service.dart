import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart';

import '../models/cart_item.dart';
import '../models/cart_item_model.dart';
import '../models/order_model.dart';
import 'cart_service.dart';

class OrderService {
  OrderService._();
  static final OrderService instance = OrderService._();

  final FirebaseAuth _auth = FirebaseAuth.instance;
  final FirebaseFirestore _db = FirebaseFirestore.instance;

  CollectionReference<Map<String, dynamic>> _ordersRef(String uid) =>
      _db.collection('users').doc(uid).collection('orders');

  Stream<List<OrderModel>> streamOrders({String status = 'All'}) {
    final user = _auth.currentUser;
    if (user == null) return Stream.value([]);

    return _ordersRef(user.uid)
        .orderBy('createdAt', descending: true)
        .snapshots()
        .map((snapshot) {
      final orders = snapshot.docs.map((doc) {
        final data = doc.data();
        return OrderModel.fromMap({
          ...data,
          'id': data['id'] as String? ?? doc.id,
        });
      }).toList();

      if (status == 'All') return orders;
      return orders.where((order) => order.status == status).toList();
    });
  }

  Future<OrderModel> placeOrder({
    required List<CartItem> cartItems,
    required double subtotal,
    required double deliveryFee,
    required double total,
    required String paymentMethod,
    required Map<String, dynamic> shippingAddress,
    List<String>? purchasedProductIds,
  }) async {
    final user = _auth.currentUser;
    if (user == null) throw Exception('Please login before placing an order.');
    final firestoreCartItems = await CartService.instance.fetchCartItems(
      user.uid,
    );
    if (firestoreCartItems.isEmpty) throw Exception('Your cart is empty.');

    final name = (shippingAddress['fullName'] as String? ?? '').trim();
    final phone = (shippingAddress['phone'] as String? ?? '').trim();
    final addressLine = (shippingAddress['addressLine1'] as String? ??
            shippingAddress['addressLine'] as String? ??
            '')
        .trim();
    final city = (shippingAddress['city'] as String? ?? '').trim();
    final district = (shippingAddress['district'] as String? ?? '').trim();
    if (name.isEmpty || phone.isEmpty || addressLine.isEmpty) {
      throw Exception('Please add a valid shipping address.');
    }
    if (city.isEmpty || district.isEmpty) {
      throw Exception('Please complete city and district in delivery address.');
    }

    final doc = _ordersRef(user.uid).doc();
    final orderId = doc.id;
    final globalDoc = _db.collection('orders').doc(doc.id);
    final orderSubtotal = firestoreCartItems.fold<double>(
      0,
      (runningTotal, item) => runningTotal + item.total,
    );
    final orderDeliveryFee =
        orderSubtotal == 0 || orderSubtotal > 15000 ? 0.0 : deliveryFee;
    final orderDiscount = orderSubtotal > 10000 ? 150.0 : 0.0;
    final orderTotal = orderSubtotal + orderDeliveryFee - orderDiscount;
    final order = OrderModel(
      id: orderId,
      userId: user.uid,
      items: firestoreCartItems.map(_cartModelToOrderItem).toList(),
      subtotal: orderSubtotal,
      deliveryFee: orderDeliveryFee,
      total: orderTotal,
      status: 'Pending',
      paymentMethod: paymentMethod,
      shippingAddress: shippingAddress,
    );

    // ignore: avoid_print
    print('Saving order to users/${user.uid}/orders/$orderId');
    final orderData = {
      ...order.toMap(
        createdAtValue: FieldValue.serverTimestamp(),
        updatedAtValue: FieldValue.serverTimestamp(),
      ),
      'userName': name,
      'userEmail': user.email ?? '',
    };
    final batch = _db.batch();
    batch.set(doc, orderData);
    batch.set(globalDoc, {
      ...orderData,
      'userOrderPath': 'users/${user.uid}/orders/$orderId',
    });
    final cartSnapshot = await _db
        .collection('users')
        .doc(user.uid)
        .collection('cart')
        .get();
    for (final cartDoc in cartSnapshot.docs) {
      batch.delete(cartDoc.reference);
    }
    await batch.commit();

    return order;
  }

  OrderItemModel _cartModelToOrderItem(CartItemModel item) {
    return OrderItemModel(
      productId: item.productId,
      name: item.name,
      imageUrl: item.imageUrl,
      price: item.price,
      quantity: item.quantity,
      size: item.selectedSize,
      color: item.selectedColor.isEmpty ? 'Default' : item.selectedColor,
    );
  }
}
