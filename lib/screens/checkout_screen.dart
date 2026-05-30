import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../core/app_routes.dart';
import '../core/app_theme.dart';
import '../core/responsive.dart';
import '../models/cart_item.dart';
import '../models/cart_item_model.dart';
import '../providers/cart_provider.dart';
import '../services/order_service.dart';
import '../services/user_service.dart';
import '../widgets/app_button.dart';
import '../widgets/top_icon_button.dart';

class CheckoutScreen extends StatefulWidget {
  const CheckoutScreen({super.key});

  @override
  State<CheckoutScreen> createState() => _CheckoutScreenState();
}

class _CheckoutScreenState extends State<CheckoutScreen> {
  int _payment = 0;
  bool _isPlacingOrder = false;
  bool _didReadArguments = false;
  List<CartItemModel>? _selectedCartItemModels;

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    if (_didReadArguments) return;

    final args = ModalRoute.of(context)?.settings.arguments;
    if (args is Map && args['cartItems'] is List) {
      final selectedItems =
          (args['cartItems'] as List).whereType<CartItemModel>().toList();
      if (selectedItems.isNotEmpty) {
        _selectedCartItemModels = selectedItems;
      }
    }
    _didReadArguments = true;
  }

  @override
  Widget build(BuildContext context) {
    final user = FirebaseAuth.instance.currentUser;
    if (user == null) {
      return Scaffold(
        backgroundColor: AppTheme.bg,
        body: SafeArea(
          child: Center(
            child: AppButton(
              text: 'Login to Checkout',
              onPressed: () => Navigator.pushNamed(context, AppRoutes.login),
            ),
          ),
        ),
      );
    }

    final cart = context.watch<CartProvider>();
    final checkoutItems = _checkoutItems(cart);
    final subtotal =
        checkoutItems.fold<double>(0.0, (total, item) => total + item.total);
    final shipping = checkoutItems.isEmpty || subtotal > 15000 ? 0.0 : 350.0;
    final discount = subtotal > 10000 ? 150.0 : 0.0;
    final total = subtotal + shipping - discount;
    final checkoutCount = checkoutItems.fold<int>(
      0,
      (runningCount, item) => runningCount + item.quantity,
    );

    return StreamBuilder<QuerySnapshot<Map<String, dynamic>>>(
      stream: UserService.instance.streamAddresses(),
      builder: (context, addressSnapshot) {
        final addressDocs = addressSnapshot.data?.docs ?? [];
        final selectedAddressDoc = _defaultAddressDoc(addressDocs);
        final selectedAddress = selectedAddressDoc?.data();
        final addressIsLoading =
            addressSnapshot.connectionState == ConnectionState.waiting;

        return Scaffold(
          backgroundColor: AppTheme.bg,
          body: SafeArea(
            child: ResponsivePage(
              padding: const EdgeInsets.symmetric(horizontal: 14),
              child: ListView(
                padding: const EdgeInsets.fromLTRB(0, 10, 0, 24),
                children: [
                  Row(
                    children: [
                      TopIconButton(
                        icon: Icons.arrow_back_ios_new,
                        onTap: () => Navigator.pop(context),
                      ),
                      const Expanded(
                        child: Center(
                          child: Text(
                            'Checkout',
                            style: TextStyle(
                              fontFamily: 'serif',
                              fontSize: 22,
                              fontWeight: FontWeight.w900,
                            ),
                          ),
                        ),
                      ),
                      const SizedBox(width: 48),
                    ],
                  ),
                  const SizedBox(height: 12),
                  const _Steps(),
                  const SizedBox(height: 18),
                  _Title(
                    title: 'Delivery Address',
                    action: selectedAddress == null ? 'Add Address' : 'Change',
                    onAction: () => _openAddressEditor(
                      selectedAddressDoc == null
                          ? null
                          : {
                              ...selectedAddressDoc.data(),
                              'id': selectedAddressDoc.id,
                            },
                    ),
                  ),
                  const SizedBox(height: 8),
                  _DeliveryAddressCard(
                    address: selectedAddress,
                    isLoading: addressIsLoading,
                    onTap: () => _openAddressEditor(
                      selectedAddressDoc == null
                          ? null
                          : {
                              ...selectedAddressDoc.data(),
                              'id': selectedAddressDoc.id,
                            },
                    ),
                  ),
                  const SizedBox(height: 18),
                  const Text(
                    'Payment Method',
                    style: TextStyle(
                      fontFamily: 'serif',
                      fontSize: 19,
                      fontWeight: FontWeight.w900,
                    ),
                  ),
                  const SizedBox(height: 8),
                  Container(
                    decoration: BoxDecoration(
                      color: Colors.white,
                      borderRadius: BorderRadius.circular(10),
                      border: Border.all(color: AppTheme.border),
                    ),
                    child: Column(
                      children: [
                        _PaymentRow(
                          index: 0,
                          group: _payment,
                          icon: Icons.credit_card,
                          title: 'Credit / Debit Card',
                          right: 'VISA  ●●',
                          onTap: () => setState(() => _payment = 0),
                        ),
                        _PaymentRow(
                          index: 1,
                          group: _payment,
                          icon: Icons.payment,
                          title: 'UPI',
                          right: 'G Pay',
                          onTap: () => setState(() => _payment = 1),
                        ),
                        _PaymentRow(
                          index: 2,
                          group: _payment,
                          icon: Icons.wallet_outlined,
                          title: 'Wallets',
                          right: 'Paytm',
                          onTap: () => setState(() => _payment = 2),
                        ),
                        _PaymentRow(
                          index: 3,
                          group: _payment,
                          icon: Icons.payments_outlined,
                          title: 'Cash on Delivery',
                          right: '',
                          onTap: () => setState(() => _payment = 3),
                        ),
                      ],
                    ),
                  ),
                  const SizedBox(height: 18),
                  const Text(
                    'Order Summary',
                    style: TextStyle(
                      fontFamily: 'serif',
                      fontSize: 19,
                      fontWeight: FontWeight.w900,
                    ),
                  ),
                  const SizedBox(height: 8),
                  Container(
                    padding: const EdgeInsets.fromLTRB(12, 10, 12, 12),
                    decoration: BoxDecoration(
                      color: Colors.white,
                      borderRadius: BorderRadius.circular(12),
                      boxShadow: [
                        BoxShadow(
                          color: Colors.black.withValues(alpha: .18),
                          blurRadius: 16,
                          offset: const Offset(0, 6),
                        ),
                      ],
                    ),
                    child: Column(
                      children: [
                        ...checkoutItems.map(
                          (item) => Padding(
                            padding: const EdgeInsets.only(bottom: 8),
                            child: Row(
                              children: [
                                ClipRRect(
                                  borderRadius: BorderRadius.circular(5),
                                  child: Container(
                                    width: 54,
                                    height: 54,
                                    color: AppTheme.primaryLight
                                        .withValues(alpha: .35),
                                    child: Padding(
                                      padding: const EdgeInsets.all(5),
                                      child: Image.asset(
                                        item.product.image,
                                        fit: BoxFit.contain,
                                      ),
                                    ),
                                  ),
                                ),
                                const SizedBox(width: 10),
                                Expanded(
                                  child: Text(
                                    '${_itemName(item.product.name)}\nDusty Pink .M',
                                    maxLines: 2,
                                    overflow: TextOverflow.ellipsis,
                                    style: const TextStyle(
                                      fontSize: 11,
                                      height: 1.25,
                                      fontWeight: FontWeight.w700,
                                    ),
                                  ),
                                ),
                                Text(
                                  'Qty: ${item.quantity}',
                                  style: const TextStyle(fontSize: 11),
                                ),
                                const SizedBox(width: 16),
                                Text(
                                  'Rs : ${item.total.toStringAsFixed(2)}',
                                  style: const TextStyle(fontSize: 11),
                                ),
                              ],
                            ),
                          ),
                        ),
                        const Divider(height: 12),
                        _SummaryRow(
                          label: 'Subtotal ($checkoutCount items)',
                          value: subtotal,
                        ),
                        _SummaryRow(
                          label: 'Shipping',
                          value: shipping,
                        ),
                        _SummaryRow(
                          label: 'Discount',
                          value: discount,
                          color: AppTheme.primary,
                        ),
                        Container(
                          margin: const EdgeInsets.only(top: 8),
                          padding: const EdgeInsets.symmetric(
                            horizontal: 12,
                            vertical: 12,
                          ),
                          decoration: BoxDecoration(
                            color: AppTheme.primaryLight.withValues(alpha: .45),
                            borderRadius: BorderRadius.circular(6),
                          ),
                          child: _SummaryRow(
                            label: 'Total Amount',
                            value: total,
                            bold: true,
                            noPadding: true,
                          ),
                        ),
                      ],
                    ),
                  ),
                  const SizedBox(height: 18),
                  Container(
                    padding: const EdgeInsets.symmetric(
                      horizontal: 14,
                      vertical: 13,
                    ),
                    decoration: BoxDecoration(
                      color: Colors.white,
                      borderRadius: BorderRadius.circular(10),
                      border: Border.all(color: AppTheme.border),
                    ),
                    child: const Row(
                      children: [
                        Icon(
                          Icons.verified_user_outlined,
                          color: AppTheme.primary,
                          size: 26,
                        ),
                        SizedBox(width: 12),
                        Expanded(
                          child: Text(
                            'Secure Payment\nYour payment details are safe with us.',
                            style: TextStyle(
                              fontSize: 10,
                              fontWeight: FontWeight.w700,
                            ),
                          ),
                        ),
                        Icon(
                          Icons.lock_outline,
                          color: AppTheme.primaryLight,
                          size: 30,
                        ),
                      ],
                    ),
                  ),
                  const SizedBox(height: 16),
                  AppButton(
                    text: _isPlacingOrder ? 'Placing Order...' : 'Place Order',
                    onPressed: checkoutItems.isEmpty ||
                            _isPlacingOrder ||
                            selectedAddress == null
                        ? null
                        : () => _placeOrder(
                              cart: cart,
                              checkoutItems: checkoutItems,
                              subtotal: subtotal,
                              shipping: shipping,
                              total: total,
                              deliveryAddress: _orderAddress(selectedAddress),
                            ),
                  ),
                ],
              ),
            ),
          ),
        );
      },
    );
  }

  QueryDocumentSnapshot<Map<String, dynamic>>? _defaultAddressDoc(
    List<QueryDocumentSnapshot<Map<String, dynamic>>> docs,
  ) {
    if (docs.isEmpty) return null;
    for (final doc in docs) {
      if (doc.data()['isDefault'] == true) return doc;
    }
    return docs.first;
  }

  void _openAddressEditor(Map<String, dynamic>? address) {
    showModalBottomSheet<void>(
      context: context,
      isScrollControlled: true,
      backgroundColor: Colors.white,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(28)),
      ),
      builder: (_) => _CheckoutAddressEditor(address: address),
    );
  }

  Map<String, dynamic> _orderAddress(Map<String, dynamic> address) {
    final addressLine1 =
        (address['addressLine1'] ?? address['addressLine'] ?? '').toString();

    return {
      'fullName': (address['fullName'] ?? '').toString(),
      'phone': (address['phone'] ?? '').toString(),
      'addressLine1': addressLine1,
      'addressLine2': (address['addressLine2'] ?? '').toString(),
      'city': (address['city'] ?? '').toString(),
      'district': (address['district'] ?? '').toString(),
      'province': (address['province'] ?? '').toString(),
      'postalCode': (address['postalCode'] ?? '').toString(),
      'country': (address['country'] ?? 'Sri Lanka').toString(),
    };
  }

  String _itemName(String name) {
    return name.contains('Laverna') ? 'Wrap Midi Dress' : name;
  }

  String _paymentMethodLabel() {
    switch (_payment) {
      case 0:
        return 'Credit / Debit Card';
      case 1:
        return 'UPI';
      case 2:
        return 'Wallets';
      case 3:
        return 'Cash on Delivery';
      default:
        return 'Cash on Delivery';
    }
  }

  List<CartItem> _checkoutItems(CartProvider cart) {
    final selectedModels = _selectedCartItemModels;
    if (selectedModels == null) return cart.items;
    return selectedModels.map((item) => item.toLegacyCartItem()).toList();
  }

  List<String>? _selectedProductIdsForOrder() {
    final selectedModels = _selectedCartItemModels;
    if (selectedModels == null) return null;
    return selectedModels.map((item) => item.productId).toList();
  }

  Future<void> _placeOrder({
    required CartProvider cart,
    required List<CartItem> checkoutItems,
    required double subtotal,
    required double shipping,
    required double total,
    required Map<String, dynamic> deliveryAddress,
  }) async {
    if (checkoutItems.isEmpty) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Your cart is empty.')),
      );
      return;
    }

    setState(() => _isPlacingOrder = true);
    try {
      await OrderService.instance.placeOrder(
        cartItems: checkoutItems,
        subtotal: subtotal,
        deliveryFee: shipping,
        total: total,
        paymentMethod: _paymentMethodLabel(),
        shippingAddress: deliveryAddress,
        purchasedProductIds: _selectedProductIdsForOrder(),
      );

      if (!mounted) return;
      if (_selectedCartItemModels == null) {
        cart.clear();
      }
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Order placed successfully')),
      );
      Navigator.pushReplacementNamed(context, AppRoutes.orders);
    } on FirebaseException catch (error) {
      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text(
            'Firebase error (${error.code}): ${error.message ?? error}',
          ),
        ),
      );
    } catch (error) {
      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
            content: Text(error.toString().replaceFirst('Exception: ', ''))),
      );
    } finally {
      if (mounted) setState(() => _isPlacingOrder = false);
    }
  }
}

class _Steps extends StatelessWidget {
  const _Steps();

  @override
  Widget build(BuildContext context) {
    return const Row(
      children: [
        Expanded(
          child: _Step(
            icon: Icons.location_on,
            text: 'Address',
            active: true,
          ),
        ),
        Expanded(
          child: Divider(
            thickness: 2,
            color: AppTheme.border,
          ),
        ),
        Expanded(
          child: _Step(
            icon: Icons.credit_card,
            text: 'Payment',
          ),
        ),
        Expanded(
          child: Divider(
            thickness: 2,
            color: AppTheme.border,
          ),
        ),
        Expanded(
          child: _Step(
            icon: Icons.receipt_long,
            text: 'Review',
          ),
        ),
      ],
    );
  }
}

class _Step extends StatelessWidget {
  final IconData icon;
  final String text;
  final bool active;

  const _Step({
    required this.icon,
    required this.text,
    this.active = false,
  });

  @override
  Widget build(BuildContext context) {
    return Column(
      children: [
        Icon(
          icon,
          color: active ? AppTheme.primary : AppTheme.muted,
          size: 23,
        ),
        Text(
          text,
          style: TextStyle(
            color: active ? AppTheme.primary : AppTheme.muted,
            fontSize: 10,
            fontWeight: FontWeight.w700,
          ),
        ),
      ],
    );
  }
}

class _DeliveryAddressCard extends StatelessWidget {
  final Map<String, dynamic>? address;
  final bool isLoading;
  final VoidCallback onTap;

  const _DeliveryAddressCard({
    required this.address,
    required this.isLoading,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    if (isLoading) {
      return Container(
        height: 96,
        decoration: BoxDecoration(
          color: Colors.white,
          borderRadius: BorderRadius.circular(14),
          border: Border.all(color: AppTheme.border),
        ),
        child: const Center(child: CircularProgressIndicator()),
      );
    }

    final data = address;
    if (data == null) {
      return InkWell(
        borderRadius: BorderRadius.circular(14),
        onTap: onTap,
        child: Container(
          padding: const EdgeInsets.all(16),
          decoration: BoxDecoration(
            color: Colors.white,
            borderRadius: BorderRadius.circular(14),
            border: Border.all(color: AppTheme.border),
          ),
          child: const Row(
            children: [
              CircleAvatar(
                radius: 23,
                backgroundColor: AppTheme.primaryLight,
                child: Icon(Icons.add_location_alt_outlined,
                    color: AppTheme.primary),
              ),
              SizedBox(width: 12),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      'No delivery address added',
                      style: TextStyle(
                        fontSize: 14,
                        fontWeight: FontWeight.w900,
                      ),
                    ),
                    SizedBox(height: 4),
                    Text(
                      'Add Address',
                      style: TextStyle(
                        color: AppTheme.primary,
                        fontSize: 12,
                        fontWeight: FontWeight.w800,
                      ),
                    ),
                  ],
                ),
              ),
              Icon(Icons.chevron_right, color: AppTheme.muted),
            ],
          ),
        ),
      );
    }

    final line1 =
        (data['addressLine1'] ?? data['addressLine'] ?? '').toString();
    final addressLines = [
      line1,
      data['addressLine2'],
      data['city'],
      data['district'],
      data['province'],
      data['postalCode'],
      data['country'] ?? 'Sri Lanka',
    ]
        .map((value) => value?.toString().trim() ?? '')
        .where((value) => value.isNotEmpty)
        .join(', ');

    return InkWell(
      borderRadius: BorderRadius.circular(14),
      onTap: onTap,
      child: Container(
        padding: const EdgeInsets.all(14),
        decoration: BoxDecoration(
          color: Colors.white,
          borderRadius: BorderRadius.circular(14),
          border: Border.all(color: AppTheme.border),
        ),
        child: Row(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            const CircleAvatar(
              radius: 22,
              backgroundColor: AppTheme.primaryLight,
              child: Icon(
                Icons.location_on,
                color: AppTheme.primary,
                size: 22,
              ),
            ),
            const SizedBox(width: 12),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    (data['fullName'] ?? 'Delivery Address').toString(),
                    style: const TextStyle(
                      fontSize: 14,
                      fontWeight: FontWeight.w900,
                    ),
                  ),
                  const SizedBox(height: 5),
                  Text(
                    addressLines,
                    style: const TextStyle(
                      color: AppTheme.muted,
                      fontSize: 11,
                      height: 1.35,
                      fontWeight: FontWeight.w700,
                    ),
                  ),
                  const SizedBox(height: 5),
                  Text(
                    'Phone: ${(data['phone'] ?? '').toString()}',
                    style: const TextStyle(
                      fontSize: 11,
                      fontWeight: FontWeight.w800,
                    ),
                  ),
                ],
              ),
            ),
            const Icon(Icons.chevron_right, color: AppTheme.muted),
          ],
        ),
      ),
    );
  }
}

class _CheckoutAddressEditor extends StatefulWidget {
  final Map<String, dynamic>? address;

  const _CheckoutAddressEditor({this.address});

  @override
  State<_CheckoutAddressEditor> createState() => _CheckoutAddressEditorState();
}

class _CheckoutAddressEditorState extends State<_CheckoutAddressEditor> {
  final _formKey = GlobalKey<FormState>();
  late final TextEditingController _fullName;
  late final TextEditingController _phone;
  late final TextEditingController _addressLine1;
  late final TextEditingController _addressLine2;
  late final TextEditingController _city;
  late final TextEditingController _district;
  late final TextEditingController _province;
  late final TextEditingController _postalCode;
  bool _saving = false;

  @override
  void initState() {
    super.initState();
    final data = widget.address ?? {};
    _fullName = TextEditingController(text: data['fullName'] as String? ?? '');
    _phone = TextEditingController(text: data['phone'] as String? ?? '');
    _addressLine1 = TextEditingController(
      text: (data['addressLine1'] ?? data['addressLine'] ?? '').toString(),
    );
    _addressLine2 =
        TextEditingController(text: data['addressLine2'] as String? ?? '');
    _city = TextEditingController(text: data['city'] as String? ?? '');
    _district = TextEditingController(text: data['district'] as String? ?? '');
    _province = TextEditingController(text: data['province'] as String? ?? '');
    _postalCode =
        TextEditingController(text: data['postalCode'] as String? ?? '');
  }

  @override
  void dispose() {
    _fullName.dispose();
    _phone.dispose();
    _addressLine1.dispose();
    _addressLine2.dispose();
    _city.dispose();
    _district.dispose();
    _province.dispose();
    _postalCode.dispose();
    super.dispose();
  }

  Future<void> _save() async {
    if (!_formKey.currentState!.validate()) return;

    setState(() => _saving = true);
    try {
      await UserService.instance.saveAddress(
        id: widget.address?['id'] as String?,
        fullName: _fullName.text,
        phone: _phone.text,
        addressLine: _addressLine1.text,
        addressLine2: _addressLine2.text,
        city: _city.text,
        district: _district.text,
        province: _province.text,
        postalCode: _postalCode.text,
        country: 'Sri Lanka',
        isDefault: true,
      );

      if (!mounted) return;
      Navigator.pop(context);
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Delivery address saved')),
      );
    } catch (e) {
      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text('Address save failed: $e')),
      );
    } finally {
      if (mounted) setState(() => _saving = false);
    }
  }

  String? _required(String? value) {
    if (value == null || value.trim().isEmpty) return 'Required';
    return null;
  }

  String? _phoneValidator(String? value) {
    final text = value?.trim() ?? '';
    if (text.isEmpty) return 'Required';
    final digits = text.replaceAll(RegExp(r'[^0-9]'), '');
    if (digits.length < 9) return 'Enter a valid phone number';
    return null;
  }

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: EdgeInsets.fromLTRB(
        18,
        18,
        18,
        MediaQuery.viewInsetsOf(context).bottom + 18,
      ),
      child: Form(
        key: _formKey,
        child: SingleChildScrollView(
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Center(
                child: Container(
                  width: 46,
                  height: 4,
                  decoration: BoxDecoration(
                    color: AppTheme.border,
                    borderRadius: BorderRadius.circular(20),
                  ),
                ),
              ),
              const SizedBox(height: 18),
              Text(
                widget.address == null
                    ? 'Add Delivery Address'
                    : 'Edit Delivery Address',
                style: const TextStyle(
                  fontSize: 20,
                  fontWeight: FontWeight.w900,
                ),
              ),
              const SizedBox(height: 16),
              _field(_fullName, 'Full Name', validator: _required),
              _field(
                _phone,
                'Phone Number',
                keyboard: TextInputType.phone,
                validator: _phoneValidator,
              ),
              _field(_addressLine1, 'Address Line 1', validator: _required),
              _field(_addressLine2, 'Address Line 2 / Area'),
              _field(_city, 'City', validator: _required),
              _field(_district, 'District', validator: _required),
              _field(_province, 'Province'),
              _field(
                _postalCode,
                'Postal Code (optional)',
                keyboard: TextInputType.number,
              ),
              TextFormField(
                initialValue: 'Sri Lanka',
                readOnly: true,
                decoration: const InputDecoration(labelText: 'Country'),
              ),
              const SizedBox(height: 16),
              SizedBox(
                width: double.infinity,
                height: 54,
                child: FilledButton(
                  style: FilledButton.styleFrom(
                    backgroundColor: AppTheme.primary,
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(18),
                    ),
                  ),
                  onPressed: _saving ? null : _save,
                  child: Text(
                    _saving ? 'Saving...' : 'Save Address',
                    style: const TextStyle(
                      color: Colors.white,
                      fontWeight: FontWeight.w900,
                    ),
                  ),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _field(
    TextEditingController controller,
    String label, {
    TextInputType keyboard = TextInputType.text,
    String? Function(String?)? validator,
  }) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 12),
      child: TextFormField(
        controller: controller,
        keyboardType: keyboard,
        decoration: InputDecoration(labelText: label),
        validator: validator,
      ),
    );
  }
}

class _Title extends StatelessWidget {
  final String title;
  final String action;
  final VoidCallback? onAction;

  const _Title({
    required this.title,
    required this.action,
    this.onAction,
  });

  @override
  Widget build(BuildContext context) {
    return Row(
      children: [
        Text(
          title,
          style: const TextStyle(
            fontFamily: 'serif',
            fontSize: 19,
            fontWeight: FontWeight.w900,
          ),
        ),
        const Spacer(),
        InkWell(
          borderRadius: BorderRadius.circular(12),
          onTap: onAction,
          child: Padding(
            padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 5),
            child: Text(
              action,
              style: const TextStyle(
                color: AppTheme.primary,
                fontSize: 12,
                fontWeight: FontWeight.w700,
              ),
            ),
          ),
        ),
      ],
    );
  }
}

class _PaymentRow extends StatelessWidget {
  final int index;
  final int group;
  final IconData icon;
  final String title;
  final String right;
  final VoidCallback onTap;

  const _PaymentRow({
    required this.index,
    required this.group,
    required this.icon,
    required this.title,
    required this.right,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    final bool selected = index == group;

    return InkWell(
      onTap: onTap,
      child: Container(
        height: 42,
        padding: const EdgeInsets.symmetric(horizontal: 10),
        decoration: BoxDecoration(
          border: Border(
            bottom: BorderSide(
              color: index == 3
                  ? Colors.transparent
                  : AppTheme.border.withValues(alpha: .8),
            ),
          ),
        ),
        child: Row(
          children: [
            _CustomRadio(selected: selected),
            const SizedBox(width: 10),
            Icon(
              icon,
              color: selected ? AppTheme.primary : AppTheme.muted,
              size: 20,
            ),
            const SizedBox(width: 12),
            Expanded(
              child: Text(
                title,
                style: const TextStyle(fontSize: 12),
              ),
            ),
            if (right.isNotEmpty)
              Text(
                right,
                style: TextStyle(
                  fontSize: 11,
                  fontWeight: FontWeight.w900,
                  color: index == 0 ? Colors.blue : AppTheme.text,
                ),
              ),
            const SizedBox(width: 6),
          ],
        ),
      ),
    );
  }
}

class _CustomRadio extends StatelessWidget {
  final bool selected;

  const _CustomRadio({
    required this.selected,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      width: 17,
      height: 17,
      padding: const EdgeInsets.all(3),
      decoration: BoxDecoration(
        shape: BoxShape.circle,
        border: Border.all(
          color: selected ? AppTheme.primary : AppTheme.muted,
          width: 1.2,
        ),
      ),
      child: selected
          ? Container(
              decoration: const BoxDecoration(
                shape: BoxShape.circle,
                color: AppTheme.primary,
              ),
            )
          : null,
    );
  }
}

class _SummaryRow extends StatelessWidget {
  final String label;
  final double value;
  final bool bold;
  final Color? color;
  final bool noPadding;

  const _SummaryRow({
    required this.label,
    required this.value,
    this.bold = false,
    this.color,
    this.noPadding = false,
  });

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: EdgeInsets.symmetric(vertical: noPadding ? 0 : 3),
      child: Row(
        children: [
          Expanded(
            child: Text(
              label,
              style: TextStyle(
                fontSize: 11,
                fontWeight: bold ? FontWeight.w900 : FontWeight.w500,
              ),
            ),
          ),
          Text(
            'Rs : ${value.toStringAsFixed(2)}',
            style: TextStyle(
              fontSize: 11,
              color: color,
              fontWeight: bold ? FontWeight.w900 : FontWeight.w600,
            ),
          ),
        ],
      ),
    );
  }
}
