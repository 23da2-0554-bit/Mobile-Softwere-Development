import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../models/providers.dart';
import '../utils/app_theme.dart';
import '../widgets/shared_widgets.dart';

class CheckoutScreen extends StatefulWidget {
  const CheckoutScreen({super.key});
  @override
  State<CheckoutScreen> createState() => _CkState();
}

class _CkState extends State<CheckoutScreen> {
  int _step = 0;
  late final TextEditingController _nm;
  late final TextEditingController _ad;
  final _ci = TextEditingController();
  late final TextEditingController _ph;
  String _pay = 'Card';
  bool _pl = false;

  @override
  void initState() {
    super.initState();
    final u = context.read<AuthProvider>().user;
    final defaultName = u != null && u.name.isNotEmpty
        ? u.name
        : (u?.email.isNotEmpty == true ? u!.email.split('@')[0] : '');
    _nm = TextEditingController(text: defaultName);
    _ad = TextEditingController(text: u?.address ?? '');
    _ph = TextEditingController(text: u?.phone ?? '');
  }

  @override
  void dispose() {
    _nm.dispose();
    _ad.dispose();
    _ci.dispose();
    _ph.dispose();
    super.dispose();
  }

  Future<void> _place() async {
    setState(() => _pl = true);
    await Future.delayed(const Duration(milliseconds: 800));
    if (!mounted) return;
    final cart = context.read<CartProvider>();
    // Place order using order provider
    context.read<OrdersProvider>().placeOrder(
        items: List.from(cart.items),
        total: cart.total,
        name: _nm.text,
        address: _ad.text,
        city: _ci.text,
        phone: _ph.text,
        payment: _pay);
    // Update user's profile with the latest delivery details
    final auth = context.read<AuthProvider>();
    await auth.updateProfile(_nm.text, _ph.text, _ad.text);
    // Clear cart and reset UI state
    cart.clear();
    setState(() {
      _pl = false;
      _step = 2;
    });
  }

  @override
  Widget build(BuildContext context) {
    final cart = context.watch<CartProvider>();
    return Scaffold(
        appBar: AppBar(title: const Text('CHECKOUT')),
        body: SingleChildScrollView(
            padding: const EdgeInsets.all(20),
            child: Column(children: [
              _stBar(),
              const SizedBox(height: 24),
              if (_step == 0) _del(),
              if (_step == 1) _pay2(cart),
              if (_step == 2) _ok(context),
            ])));
  }

  Widget _stBar() =>
      Row(children: [_sc(0, '1'), _sl(), _sc(1, '2'), _sl(), _sc(2, '3')]);
  Widget _sc(int s, String l) {
    final done = _step > s;
    final act = _step == s;
    return Container(
        width: 40,
        height: 40,
        decoration: BoxDecoration(
            color: done
                ? AppColors.rcNormal
                : act
                    ? AppColors.tealMid
                    : AppColors.ivoryMid,
            shape: BoxShape.circle,
            border: Border.all(
                color: act ? AppColors.tealBright : AppColors.ivoryDark)),
        child: Center(
            child: done
                ? const Icon(Icons.check, size: 18, color: Colors.white)
                : Text(l,
                    style: TextStyle(
                        fontWeight: FontWeight.w800,
                        color: act ? AppColors.tealPale : AppColors.textMid))));
  }

  Widget _sl() =>
      Expanded(child: Container(height: 1, color: AppColors.ivoryDark));

  Widget _del() =>
      Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
        const Text('DELIVERY DETAILS',
            style: TextStyle(
                fontSize: 14,
                fontWeight: FontWeight.w800,
                color: AppColors.tealDark,
                letterSpacing: 1.5)),
        const SizedBox(height: 16),
        TextField(
            controller: _nm,
            decoration: const InputDecoration(
                labelText: 'Full Name',
                prefixIcon: Icon(Icons.person_outline))),
        const SizedBox(height: 12),
        TextField(
            controller: _ad,
            decoration: const InputDecoration(
                labelText: 'Delivery Address',
                prefixIcon: Icon(Icons.location_on_outlined))),
        const SizedBox(height: 12),
        TextField(
            controller: _ci,
            decoration: const InputDecoration(
                labelText: 'City',
                prefixIcon: Icon(Icons.location_city_outlined))),
        const SizedBox(height: 12),
        TextField(
            controller: _ph,
            keyboardType: TextInputType.phone,
            decoration: const InputDecoration(
                labelText: 'Phone Number',
                prefixIcon: Icon(Icons.phone_outlined))),
        const SizedBox(height: 24),
        PrimaryBtn(label: 'CONTINUE', onTap: () => setState(() => _step = 1)),
      ]);

  Widget _pay2(CartProvider cart) =>
      Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
        const Text('PAYMENT METHOD',
            style: TextStyle(
                fontSize: 14,
                fontWeight: FontWeight.w800,
                color: AppColors.tealDark,
                letterSpacing: 1.5)),
        const SizedBox(height: 14),
        _po('Card', Icons.credit_card_outlined),
        const SizedBox(height: 10),
        _po('Cash on Delivery', Icons.payments_outlined),
        const SizedBox(height: 20),
        Container(
            padding: const EdgeInsets.all(16),
            decoration: BoxDecoration(
                color: AppColors.tealFaint,
                borderRadius: BorderRadius.circular(14),
                border: Border.all(
                    color: AppColors.tealBright.withValues(alpha: 0.3))),
            child: Column(children: [
              ...cart.items.map((i) => Padding(
                  padding: const EdgeInsets.only(bottom: 6),
                  child: Row(
                      mainAxisAlignment: MainAxisAlignment.spaceBetween,
                      children: [
                        Expanded(
                            child: Text('${i.name} ×${i.quantity}',
                                style: const TextStyle(
                                    fontSize: 13, color: AppColors.textDark))),
                        Text('Rs ${(i.price * i.quantity).toStringAsFixed(0)}',
                            style: const TextStyle(
                                fontSize: 13,
                                fontWeight: FontWeight.w700,
                                color: AppColors.tealDark))
                      ]))),
              const TealDivider(),
              const SizedBox(height: 8),
              Row(mainAxisAlignment: MainAxisAlignment.spaceBetween, children: [
                const Text('TOTAL',
                    style: TextStyle(
                        fontWeight: FontWeight.w900,
                        color: AppColors.tealDark)),
                Text('Rs ${cart.total.toStringAsFixed(0)}',
                    style: const TextStyle(
                        fontWeight: FontWeight.w900,
                        fontSize: 17,
                        color: AppColors.tealDark))
              ]),
            ])),
        const SizedBox(height: 24),
        PrimaryBtn(label: 'PLACE ORDER  ✦', onTap: _place, loading: _pl),
      ]);

  Widget _po(String m, IconData ic) => GestureDetector(
      onTap: () => setState(() => _pay = m),
      child: Container(
          padding: const EdgeInsets.all(14),
          decoration: BoxDecoration(
              color: _pay == m ? AppColors.tealFaint : Colors.white,
              borderRadius: BorderRadius.circular(12),
              border: Border.all(
                  color: _pay == m ? AppColors.tealBright : AppColors.ivoryDark,
                  width: _pay == m ? 1.5 : 1)),
          child: Row(children: [
            Icon(ic, color: AppColors.textMid),
            const SizedBox(width: 12),
            Text(m,
                style: const TextStyle(
                    fontWeight: FontWeight.w700,
                    color: AppColors.textDark,
                    fontSize: 14)),
            const Spacer(),
            if (_pay == m)
              const Icon(Icons.check_circle,
                  color: AppColors.tealNormal, size: 22)
          ])));

  Widget _ok(BuildContext context) => Column(children: [
        const SizedBox(height: 20),
        Container(
            width: 96,
            height: 96,
            decoration: const BoxDecoration(
                color: AppColors.tealFaint, shape: BoxShape.circle),
            child: const Icon(Icons.check_circle_outline,
                size: 54, color: AppColors.tealNormal)),
        const SizedBox(height: 20),
        const Text('ORDER PLACED!',
            style: TextStyle(
                fontSize: 26,
                fontWeight: FontWeight.w900,
                color: AppColors.tealDark,
                letterSpacing: 2)),
        const SizedBox(height: 8),
        const Text('Thank you for choosing Asfa Fashion!',
            textAlign: TextAlign.center,
            style: TextStyle(color: AppColors.textMid, fontSize: 14)),
        const SizedBox(height: 24),
        Container(
            padding: const EdgeInsets.all(16),
            decoration: BoxDecoration(
                color: AppColors.tealFaint,
                borderRadius: BorderRadius.circular(14),
                border: Border.all(
                    color: AppColors.tealBright.withValues(alpha: 0.35))),
            child: const Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text('ESTIMATED DELIVERY',
                            style: TextStyle(
                                fontSize: 10,
                                fontWeight: FontWeight.w700,
                                color: AppColors.textMid,
                                letterSpacing: 1)),
                        SizedBox(height: 4),
                        Text('3–5 Business Days',
                            style: TextStyle(
                                fontSize: 14,
                                fontWeight: FontWeight.w800,
                                color: AppColors.tealDark))
                      ]),
                  Icon(Icons.local_shipping_outlined,
                      color: AppColors.tealNormal, size: 32)
                ])),
        const SizedBox(height: 28),
        PrimaryBtn(
            label: 'VIEW MY ORDERS',
            onTap: () => Navigator.pushNamed(context, '/orders')),
        const SizedBox(height: 12),
        OutlineBtn(
            label: 'CONTINUE SHOPPING',
            onTap: () => Navigator.pushNamedAndRemoveUntil(
                context, '/home', (_) => false)),
      ]);
}
