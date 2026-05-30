import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:flutter/material.dart';

import '../core/app_routes.dart';
import '../core/app_theme.dart';
import '../services/user_service.dart';
import '../widgets/empty_state.dart';

class AddressScreen extends StatelessWidget {
  const AddressScreen({super.key});

  void _openEditor(BuildContext context, [Map<String, dynamic>? address]) {
    showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      backgroundColor: Colors.white,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(24)),
      ),
      builder: (_) => _AddressEditor(address: address),
    );
  }

  Future<void> _delete(BuildContext context, String id) async {
    try {
      await UserService.instance.deleteAddress(id);
      if (!context.mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Address deleted')),
      );
    } catch (e) {
      if (!context.mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text('Delete failed: $e')),
      );
    }
  }

  @override
  Widget build(BuildContext context) {
    final user = FirebaseAuth.instance.currentUser;
    if (user == null) {
      return Scaffold(
        appBar: AppBar(title: const Text('My Addresses')),
        body: EmptyState(
          title: 'Please login to view addresses',
          subtitle: 'Sign in to save and load your delivery addresses.',
          icon: Icons.location_on_outlined,
          onAction: () => Navigator.pushNamed(context, AppRoutes.login),
        ),
      );
    }

    return Scaffold(
      appBar: AppBar(title: const Text('My Addresses')),
      floatingActionButton: FloatingActionButton.extended(
        onPressed: () => _openEditor(context),
        icon: const Icon(Icons.add),
        label: const Text('Add Address'),
      ),
      body: StreamBuilder<QuerySnapshot<Map<String, dynamic>>>(
        stream: UserService.instance.streamAddresses(),
        builder: (context, snapshot) {
          if (snapshot.connectionState == ConnectionState.waiting) {
            return const Center(child: CircularProgressIndicator());
          }
          final docs = snapshot.data?.docs ?? [];
          if (docs.isEmpty) {
            return EmptyState(
              title: 'No addresses saved',
              subtitle: 'Add a delivery address for faster checkout.',
              icon: Icons.location_on_outlined,
              onAction: () => _openEditor(context),
            );
          }

          return ListView.separated(
            padding: const EdgeInsets.fromLTRB(16, 14, 16, 100),
            itemCount: docs.length,
            separatorBuilder: (_, __) => const SizedBox(height: 12),
            itemBuilder: (context, index) {
              final data = docs[index].data();
              return Container(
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
                      backgroundColor: AppTheme.primaryLight,
                      child: Icon(Icons.location_on_outlined,
                          color: AppTheme.primary),
                    ),
                    const SizedBox(width: 12),
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            data['fullName'] as String? ?? 'Address',
                            style: const TextStyle(
                              fontWeight: FontWeight.w900,
                              fontSize: 15,
                            ),
                          ),
                          const SizedBox(height: 5),
                          Text(
                            [
                              data['addressLine'],
                              data['city'],
                              data['district'],
                              data['postalCode'],
                            ]
                                .whereType<String>()
                                .where((e) => e.isNotEmpty)
                                .join(', '),
                            style: const TextStyle(
                              color: AppTheme.muted,
                              height: 1.35,
                            ),
                          ),
                          const SizedBox(height: 5),
                          Text(data['phone'] as String? ?? ''),
                        ],
                      ),
                    ),
                    PopupMenuButton<String>(
                      onSelected: (value) {
                        if (value == 'edit') _openEditor(context, data);
                        if (value == 'delete') _delete(context, docs[index].id);
                      },
                      itemBuilder: (_) => const [
                        PopupMenuItem(value: 'edit', child: Text('Edit')),
                        PopupMenuItem(value: 'delete', child: Text('Delete')),
                      ],
                    ),
                  ],
                ),
              );
            },
          );
        },
      ),
    );
  }
}

class _AddressEditor extends StatefulWidget {
  final Map<String, dynamic>? address;

  const _AddressEditor({this.address});

  @override
  State<_AddressEditor> createState() => _AddressEditorState();
}

class _AddressEditorState extends State<_AddressEditor> {
  final _formKey = GlobalKey<FormState>();
  late final TextEditingController _fullName;
  late final TextEditingController _phone;
  late final TextEditingController _addressLine;
  late final TextEditingController _city;
  late final TextEditingController _district;
  late final TextEditingController _postalCode;
  bool _saving = false;

  @override
  void initState() {
    super.initState();
    final data = widget.address ?? {};
    _fullName = TextEditingController(text: data['fullName'] as String? ?? '');
    _phone = TextEditingController(text: data['phone'] as String? ?? '');
    _addressLine =
        TextEditingController(text: data['addressLine'] as String? ?? '');
    _city = TextEditingController(text: data['city'] as String? ?? '');
    _district = TextEditingController(text: data['district'] as String? ?? '');
    _postalCode =
        TextEditingController(text: data['postalCode'] as String? ?? '');
  }

  @override
  void dispose() {
    _fullName.dispose();
    _phone.dispose();
    _addressLine.dispose();
    _city.dispose();
    _district.dispose();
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
        addressLine: _addressLine.text,
        city: _city.text,
        district: _district.text,
        postalCode: _postalCode.text,
      );
      if (!mounted) return;
      Navigator.pop(context);
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Address saved')),
      );
    } catch (e) {
      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text('Save failed: $e')),
      );
    } finally {
      if (mounted) setState(() => _saving = false);
    }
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
            children: [
              Text(
                widget.address == null ? 'Add Address' : 'Edit Address',
                style:
                    const TextStyle(fontSize: 20, fontWeight: FontWeight.w900),
              ),
              const SizedBox(height: 16),
              _field(_fullName, 'Full name'),
              _field(_phone, 'Phone number', keyboard: TextInputType.phone),
              _field(_addressLine, 'Address line'),
              _field(_city, 'City'),
              _field(_district, 'District'),
              _field(_postalCode, 'Postal code',
                  keyboard: TextInputType.number),
              const SizedBox(height: 10),
              SizedBox(
                width: double.infinity,
                child: FilledButton(
                  onPressed: _saving ? null : _save,
                  child: Text(_saving ? 'Saving...' : 'Save Address'),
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
  }) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 12),
      child: TextFormField(
        controller: controller,
        keyboardType: keyboard,
        decoration: InputDecoration(labelText: label),
        validator: (value) =>
            value == null || value.trim().isEmpty ? 'Required' : null,
      ),
    );
  }
}
