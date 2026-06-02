import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:firebase_auth/firebase_auth.dart' hide AuthProvider;
import '../models/models.dart';
import '../models/providers.dart';
import '../services/firestore_service.dart';
import '../utils/app_theme.dart';
import '../widgets/shared_widgets.dart';

class DeliveryAddressesScreen extends StatefulWidget {
  const DeliveryAddressesScreen({super.key});

  @override
  State<DeliveryAddressesScreen> createState() => _DeliveryAddressesScreenState();
}

class _DeliveryAddressesScreenState extends State<DeliveryAddressesScreen> {
  final FirestoreService _firestore = FirestoreService();

  // Controllers live on the state so they survive hot reload; disposed properly.
  final _nameCtrl    = TextEditingController();
  final _addressCtrl = TextEditingController();
  final _cityCtrl    = TextEditingController();
  final _phoneCtrl   = TextEditingController();

  @override
  void dispose() {
    _nameCtrl.dispose();
    _addressCtrl.dispose();
    _cityCtrl.dispose();
    _phoneCtrl.dispose();
    super.dispose();
  }

  void _showAddressDialog([AddressModel? address]) {
    final isEditing = address != null;

    // Pre-fill controllers BEFORE the sheet opens
    if (isEditing) {
      _nameCtrl.text    = address.name;
      _addressCtrl.text = address.addressLine;
      _cityCtrl.text    = address.city;
      _phoneCtrl.text   = address.phone;
    } else {
      _nameCtrl.clear();
      _addressCtrl.clear();
      _cityCtrl.clear();
      _phoneCtrl.clear();
    }

    // Capture outer-scope objects BEFORE the async sheet so we never cross an
    // async gap with a stale BuildContext.
    final scaffoldMessenger = ScaffoldMessenger.of(context);
    final authProvider      = context.read<AuthProvider>();

    showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      backgroundColor: AppColors.white,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(20)),
      ),
      builder: (sheetCtx) {
        // ── Local state for this dialog instance ──────────────────
        // A fresh key is REQUIRED here – a shared GlobalKey attached to a
        // Form inside a bottom-sheet modal fails because the key may still be
        // registered from a previous build, making currentState null.
        final localFormKey = GlobalKey<FormState>();
        String selectedLabel = isEditing ? address.label : 'Home';
        bool   isDefault     = isEditing ? address.isDefault : false;
        bool   saving        = false;

        return StatefulBuilder(
          builder: (_, setModalState) {
            Future<void> onSave() async {
              // Validate using the LOCAL key (always non-null here)
              if (!localFormKey.currentState!.validate()) return;

              setModalState(() => saving = true);

              final uid = FirebaseAuth.instance.currentUser?.uid;
              if (uid == null) {
                setModalState(() => saving = false);
                return;
              }

              try {
                final newAddress = AddressModel(
                  id:          isEditing ? address.id : '',
                  name:        _nameCtrl.text.trim(),
                  addressLine: _addressCtrl.text.trim(),
                  city:        _cityCtrl.text.trim(),
                  phone:       _phoneCtrl.text.trim(),
                  label:       selectedLabel,
                  isDefault:   isDefault,
                );

                if (isEditing) {
                  await _firestore.updateAddress(uid, newAddress);
                } else {
                  await _firestore.addAddress(uid, newAddress);
                }

                // Keep user profile in sync if this is the default address
                if (isDefault) {
                  await authProvider.updateProfile(
                    _nameCtrl.text.trim(),
                    _phoneCtrl.text.trim(),
                    '${_addressCtrl.text.trim()}, ${_cityCtrl.text.trim()}',
                  );
                }

                if (sheetCtx.mounted) Navigator.pop(sheetCtx);

                scaffoldMessenger.showSnackBar(SnackBar(
                  content: Row(children: [
                    const Icon(Icons.check_circle_outline, color: Colors.white, size: 20),
                    const SizedBox(width: 10),
                    Text(isEditing ? 'Address updated!' : 'Address saved!',
                        style: const TextStyle(color: Colors.white)),
                  ]),
                  backgroundColor: AppColors.tealMid,
                  behavior: SnackBarBehavior.floating,
                  shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(10)),
                  margin: const EdgeInsets.all(16),
                ));
              } catch (e) {
                setModalState(() => saving = false);
                scaffoldMessenger.showSnackBar(SnackBar(
                  content: Row(children: [
                    const Icon(Icons.error_outline, color: Colors.white, size: 20),
                    const SizedBox(width: 10),
                    Expanded(child: Text('Failed to save: $e',
                        style: const TextStyle(color: Colors.white))),
                  ]),
                  backgroundColor: Colors.red.shade700,
                  behavior: SnackBarBehavior.floating,
                  shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(10)),
                  margin: const EdgeInsets.all(16),
                ));
              }
            }

            return Padding(
              padding: EdgeInsets.only(
                left: 20, right: 20, top: 20,
                bottom: MediaQuery.of(sheetCtx).viewInsets.bottom + 20,
              ),
              child: Form(
                key: localFormKey,
                child: SingleChildScrollView(
                  child: Column(
                    mainAxisSize: MainAxisSize.min,
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Center(
                        child: Container(
                          width: 40, height: 4,
                          decoration: BoxDecoration(
                            color: AppColors.ivoryDark,
                            borderRadius: BorderRadius.circular(2),
                          ),
                        ),
                      ),
                      const SizedBox(height: 16),
                      Text(
                        isEditing ? 'EDIT ADDRESS' : 'ADD NEW ADDRESS',
                        style: const TextStyle(
                          fontSize: 15, fontWeight: FontWeight.w800,
                          color: AppColors.tealDark, letterSpacing: 1.5,
                        ),
                      ),
                      const SizedBox(height: 16),
                      TextFormField(
                        controller: _nameCtrl,
                        textInputAction: TextInputAction.next,
                        decoration: const InputDecoration(
                          labelText: 'Receiver Name',
                          prefixIcon: Icon(Icons.person_outline),
                        ),
                        validator: (v) =>
                            (v == null || v.trim().isEmpty) ? 'Enter receiver\'s name' : null,
                      ),
                      const SizedBox(height: 12),
                      TextFormField(
                        controller: _addressCtrl,
                        textInputAction: TextInputAction.next,
                        decoration: const InputDecoration(
                          labelText: 'Street Address',
                          prefixIcon: Icon(Icons.location_on_outlined),
                        ),
                        validator: (v) =>
                            (v == null || v.trim().isEmpty) ? 'Enter street address' : null,
                      ),
                      const SizedBox(height: 12),
                      TextFormField(
                        controller: _cityCtrl,
                        textInputAction: TextInputAction.next,
                        decoration: const InputDecoration(
                          labelText: 'City',
                          prefixIcon: Icon(Icons.location_city_outlined),
                        ),
                        validator: (v) =>
                            (v == null || v.trim().isEmpty) ? 'Enter city' : null,
                      ),
                      const SizedBox(height: 12),
                      TextFormField(
                        controller: _phoneCtrl,
                        keyboardType: TextInputType.phone,
                        textInputAction: TextInputAction.done,
                        decoration: const InputDecoration(
                          labelText: 'Contact Phone',
                          prefixIcon: Icon(Icons.phone_outlined),
                        ),
                        validator: (v) =>
                            (v == null || v.trim().isEmpty) ? 'Enter phone number' : null,
                      ),
                      const SizedBox(height: 16),
                      const Text(
                        'Address Label',
                        style: TextStyle(
                          fontSize: 12, fontWeight: FontWeight.w700,
                          color: AppColors.textDark,
                        ),
                      ),
                      const SizedBox(height: 8),
                      Row(
                        children: ['Home', 'Work', 'Other'].map((lbl) {
                          final sel = selectedLabel == lbl;
                          return Padding(
                            padding: const EdgeInsets.only(right: 10),
                            child: ChoiceChip(
                              label: Text(lbl),
                              selected: sel,
                              selectedColor: AppColors.tealNormal,
                              labelStyle: TextStyle(
                                color: sel ? Colors.white : AppColors.textDark,
                                fontWeight: FontWeight.w600,
                                fontSize: 12,
                              ),
                              onSelected: (v) {
                                if (v) setModalState(() => selectedLabel = lbl);
                              },
                            ),
                          );
                        }).toList(),
                      ),
                      const SizedBox(height: 16),
                      SwitchListTile(
                        contentPadding: EdgeInsets.zero,
                        title: const Text(
                          'Set as Default Delivery Address',
                          style: TextStyle(
                            fontSize: 13, fontWeight: FontWeight.w700,
                            color: AppColors.textDark,
                          ),
                        ),
                        subtitle: const Text(
                          'Auto-selected during checkout.',
                          style: TextStyle(fontSize: 11, color: AppColors.textMid),
                        ),
                        value: isDefault,
                        activeColor: AppColors.tealNormal,
                        onChanged: (v) => setModalState(() => isDefault = v),
                      ),
                      const SizedBox(height: 24),
                      SizedBox(
                        width: double.infinity,
                        child: ElevatedButton(
                          onPressed: saving ? null : onSave,
                          child: saving
                              ? const SizedBox(
                                  height: 20, width: 20,
                                  child: CircularProgressIndicator(
                                    strokeWidth: 2, color: AppColors.tealPale))
                              : Text(isEditing ? 'SAVE CHANGES' : 'SAVE ADDRESS'),
                        ),
                      ),
                      const SizedBox(height: 8),
                    ],
                  ),
                ),
              ),
            );
          },
        );
      },
    );
  }

  void _showSnack(String msg, {required bool isError}) {
    if (!mounted) return;
    ScaffoldMessenger.of(context).showSnackBar(SnackBar(
      content: Row(children: [
        Icon(isError ? Icons.error_outline : Icons.check_circle_outline, color: Colors.white, size: 20),
        const SizedBox(width: 10),
        Expanded(child: Text(msg, style: const TextStyle(color: Colors.white))),
      ]),
      backgroundColor: isError ? Colors.red.shade700 : AppColors.tealMid,
      behavior: SnackBarBehavior.floating,
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(10)),
      margin: const EdgeInsets.all(16),
    ));
  }

  Future<void> _deleteAddress(String addressId) async {
    final uid = FirebaseAuth.instance.currentUser?.uid;
    if (uid != null) {
      await _firestore.deleteAddress(uid, addressId);
      _showSnack('Address deleted successfully', isError: false);
    }
  }

  Future<void> _setDefault(AddressModel address) async {
    final uid = FirebaseAuth.instance.currentUser?.uid;
    if (uid != null) {
      await _firestore.setDefaultAddress(uid, address);
      if (mounted) {
        // Sync local provider State
        await context.read<AuthProvider>().updateProfile(
          address.name,
          address.phone,
          '${address.addressLine}, ${address.city}',
        );
      }
      _showSnack('Default address updated', isError: false);
    }
  }

  @override
  Widget build(BuildContext context) {
    final uid = FirebaseAuth.instance.currentUser?.uid;
    if (uid == null) {
      return Scaffold(
        appBar: AppBar(title: const Text('DELIVERY ADDRESSES')),
        body: const Center(child: Text('Please log in to manage your addresses.')),
      );
    }

    return Scaffold(
      appBar: AppBar(
        title: const Text('DELIVERY ADDRESSES'),
      ),
      body: StreamBuilder<List<AddressModel>>(
        stream: _firestore.getAddressesStream(uid),
        builder: (context, snapshot) {
          if (snapshot.connectionState == ConnectionState.waiting) {
            return const Center(child: CircularProgressIndicator(color: AppColors.tealNormal));
          }
          if (snapshot.hasError) {
            return Center(child: Text('Error: ${snapshot.error}'));
          }

          final list = snapshot.data ?? [];
          if (list.isEmpty) {
            return Center(
              child: Padding(
                padding: const EdgeInsets.all(32.0),
                child: Column(
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: [
                    Container(
                      width: 80,
                      height: 80,
                      decoration: const BoxDecoration(
                        color: AppColors.tealFaint,
                        shape: BoxShape.circle,
                      ),
                      child: const Icon(Icons.location_on_outlined, color: AppColors.tealNormal, size: 40),
                    ),
                    const SizedBox(height: 20),
                    const Text(
                      'No Addresses Saved Yet',
                      style: TextStyle(fontSize: 16, fontWeight: FontWeight.w800, color: AppColors.textDark),
                    ),
                    const SizedBox(height: 8),
                    const Text(
                      'Add your shipping address details to enable faster and secure checkout experience.',
                      textAlign: TextAlign.center,
                      style: TextStyle(fontSize: 12, color: AppColors.textMid, height: 1.4),
                    ),
                    const SizedBox(height: 24),
                    ElevatedButton.icon(
                      onPressed: () => _showAddressDialog(),
                      icon: const Icon(Icons.add, size: 18),
                      label: const Text('ADD FIRST ADDRESS'),
                      style: ElevatedButton.styleFrom(
                        backgroundColor: AppColors.tealMid,
                        padding: const EdgeInsets.symmetric(horizontal: 24, vertical: 12),
                      ),
                    ),
                  ],
                ),
              ),
            );
          }

          return ListView.builder(
            padding: const EdgeInsets.all(20),
            itemCount: list.length,
            itemBuilder: (ctx, index) {
              final addr = list[index];
              return Container(
                margin: const EdgeInsets.only(bottom: 16),
                decoration: BoxDecoration(
                  color: AppColors.white,
                  borderRadius: BorderRadius.circular(16),
                  border: Border.all(
                    color: addr.isDefault ? AppColors.tealBright : AppColors.ivoryDark,
                    width: addr.isDefault ? 1.5 : 1,
                  ),
                  boxShadow: addr.isDefault
                      ? [
                          BoxShadow(
                            color: AppColors.tealNormal.withValues(alpha: 0.05),
                            blurRadius: 10,
                            offset: const Offset(0, 4),
                          )
                        ]
                      : null,
                ),
                child: Padding(
                  padding: const EdgeInsets.all(16),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Row(
                        children: [
                          Container(
                            padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
                            decoration: BoxDecoration(
                              color: AppColors.tealFaint,
                              borderRadius: BorderRadius.circular(6),
                            ),
                            child: Text(
                              addr.label.toUpperCase(),
                              style: const TextStyle(
                                fontSize: 10,
                                fontWeight: FontWeight.w800,
                                color: AppColors.tealDark,
                                letterSpacing: 1,
                              ),
                            ),
                          ),
                          const Spacer(),
                          if (addr.isDefault)
                            Row(
                              children: [
                                Icon(Icons.check_circle_rounded, color: AppColors.tealNormal, size: 16),
                                const SizedBox(width: 4),
                                const Text(
                                  'Default Address',
                                  style: TextStyle(
                                    fontSize: 11,
                                    fontWeight: FontWeight.w700,
                                    color: AppColors.tealDark,
                                  ),
                                ),
                              ],
                            )
                          else
                            TextButton(
                              onPressed: () => _setDefault(addr),
                              style: TextButton.styleFrom(
                                padding: EdgeInsets.zero,
                                minimumSize: Size.zero,
                                tapTargetSize: MaterialTapTargetSize.shrinkWrap,
                              ),
                              child: const Text(
                                'Make Default',
                                style: TextStyle(
                                  fontSize: 12,
                                  fontWeight: FontWeight.w600,
                                  color: AppColors.rcDark,
                                ),
                              ),
                            ),
                        ],
                      ),
                      const SizedBox(height: 14),
                      Text(
                        addr.name,
                        style: const TextStyle(
                          fontSize: 14,
                          fontWeight: FontWeight.w800,
                          color: AppColors.textDark,
                        ),
                      ),
                      const SizedBox(height: 6),
                      Text(
                        addr.addressLine,
                        style: const TextStyle(
                          fontSize: 12.5,
                          color: AppColors.textMid,
                          height: 1.4,
                        ),
                      ),
                      Text(
                        addr.city,
                        style: const TextStyle(
                          fontSize: 12.5,
                          color: AppColors.textMid,
                          height: 1.4,
                        ),
                      ),
                      const SizedBox(height: 8),
                      Row(
                        children: [
                          const Icon(Icons.phone_outlined, size: 14, color: AppColors.textMid),
                          const SizedBox(width: 6),
                          Text(
                            addr.phone,
                            style: const TextStyle(
                              fontSize: 12,
                              color: AppColors.textMid,
                              fontWeight: FontWeight.w600,
                            ),
                          ),
                        ],
                      ),
                      const SizedBox(height: 12),
                      const Divider(height: 1),
                      const SizedBox(height: 10),
                      Row(
                        mainAxisAlignment: MainAxisAlignment.end,
                        children: [
                          TextButton.icon(
                            onPressed: () => _showAddressDialog(addr),
                            icon: const Icon(Icons.edit_outlined, size: 16),
                            label: const Text('Edit'),
                            style: TextButton.styleFrom(
                              foregroundColor: AppColors.textDark,
                              textStyle: const TextStyle(fontSize: 13, fontWeight: FontWeight.w700),
                            ),
                          ),
                          const SizedBox(width: 12),
                          TextButton.icon(
                            onPressed: () => _deleteAddress(addr.id),
                            icon: const Icon(Icons.delete_outline, size: 16),
                            label: const Text('Delete'),
                            style: TextButton.styleFrom(
                              foregroundColor: Colors.red.shade700,
                              textStyle: const TextStyle(fontSize: 13, fontWeight: FontWeight.w700),
                            ),
                          ),
                        ],
                      ),
                    ],
                  ),
                ),
              );
            },
          );
        },
      ),
      bottomNavigationBar: SafeArea(
        child: Padding(
          padding: const EdgeInsets.all(20),
          child: ElevatedButton.icon(
            onPressed: () => _showAddressDialog(),
            icon: const Icon(Icons.add, color: AppColors.tealPale),
            label: const Text(
              'ADD NEW ADDRESS',
              style: TextStyle(
                fontWeight: FontWeight.w800,
                letterSpacing: 1.5,
                fontSize: 12,
                color: AppColors.tealPale,
              ),
            ),
            style: ElevatedButton.styleFrom(
              padding: const EdgeInsets.symmetric(vertical: 14),
              backgroundColor: AppColors.tealMid,
            ),
          ),
        ),
      ),
    );
  }
}
