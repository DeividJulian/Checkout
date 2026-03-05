import 'package:flutter/material.dart';

import 'cart_item.dart';
import 'checkout_record.dart';
import 'database_helper.dart';
import 'payment_data.dart';
import 'saved_card.dart';

void main() => runApp(const CheckoutApp());

class CheckoutApp extends StatelessWidget {
  const CheckoutApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      debugShowCheckedModeBanner: false,
      title: 'Checkout',
      theme: ThemeData(
        useMaterial3: true,
        scaffoldBackgroundColor: const Color(0xFFF2F4FA),
        colorScheme: ColorScheme.fromSeed(seedColor: const Color(0xFF4C6FFF)),
      ),
      home: const ProductScreen(),
    );
  }
}

class Product {
  final String id;
  final String name;
  final double price;
  final IconData icon;

  const Product(this.id, this.name, this.price, this.icon);
}

const products = <Product>[
  Product('p1', 'Nike Air Zoom', 760, Icons.directions_run),
  Product('p2', 'Nike Dri-FIT', 320, Icons.checkroom_outlined),
  Product('p3', 'Nike Flex', 280, Icons.hiking),
  Product('p4', 'Nike Utility', 420, Icons.backpack_outlined),
  Product('p5', 'Sports Watch', 500, Icons.watch_outlined),
];

class ProductScreen extends StatefulWidget {
  const ProductScreen({super.key});

  @override
  State<ProductScreen> createState() => _ProductScreenState();
}

class _ProductScreenState extends State<ProductScreen> {
  final Map<String, int> qty = <String, int>{for (final p in products) p.id: 0};

  List<CartItem> get selectedItems {
    return products
        .where((p) => (qty[p.id] ?? 0) > 0)
        .map(
          (p) => CartItem(
            productId: p.id,
            productName: p.name,
            unitPrice: p.price,
            quantity: qty[p.id]!,
          ),
        )
        .toList();
  }

  double get subtotal =>
      selectedItems.fold(0, (sum, item) => sum + item.total);

  void add(String id) => setState(() => qty[id] = (qty[id] ?? 0) + 1);

  void remove(String id) => setState(() {
        final value = qty[id] ?? 0;
        if (value > 0) qty[id] = value - 1;
      });

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        backgroundColor: Colors.transparent,
        title: const Text('Productos', style: TextStyle(fontWeight: FontWeight.w700)),
        actions: [
          IconButton(
            tooltip: 'Informacion guardada',
            onPressed: () => Navigator.push(
              context,
              MaterialPageRoute<void>(builder: (_) => const SavedInfoScreen()),
            ),
            icon: const Icon(Icons.storage_outlined),
          ),
        ],
      ),
      body: Column(
        children: [
          Expanded(
            child: ListView.separated(
              padding: const EdgeInsets.all(16),
              itemCount: products.length,
              separatorBuilder: (_, index) => const SizedBox(height: 10),
              itemBuilder: (_, i) {
                final p = products[i];
                final value = qty[p.id] ?? 0;
                return Container(
                  padding: const EdgeInsets.all(12),
                  decoration: BoxDecoration(
                    color: Colors.white,
                    borderRadius: BorderRadius.circular(12),
                  ),
                  child: Row(
                    children: [
                      Container(
                        width: 44,
                        height: 44,
                        decoration: BoxDecoration(
                          color: const Color(0xFFEAF0FF),
                          borderRadius: BorderRadius.circular(12),
                        ),
                        child: Icon(p.icon, color: const Color(0xFF4C6FFF)),
                      ),
                      const SizedBox(width: 12),
                      Expanded(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text(p.name, style: const TextStyle(fontWeight: FontWeight.w700)),
                            Text(money(p.price),
                                style: const TextStyle(
                                  color: Color(0xFF4C6FFF),
                                  fontWeight: FontWeight.w800,
                                )),
                          ],
                        ),
                      ),
                      IconButton(
                        onPressed: () => remove(p.id),
                        icon: const Icon(Icons.remove_circle_outline),
                      ),
                      Text('$value', style: const TextStyle(fontWeight: FontWeight.w700)),
                      IconButton(
                        onPressed: () => add(p.id),
                        icon: const Icon(Icons.add_circle_outline),
                      ),
                    ],
                  ),
                );
              },
            ),
          ),
          Container(
            padding: const EdgeInsets.fromLTRB(16, 12, 16, 16),
            color: Colors.white,
            child: Column(
              children: [
                Row(
                  children: [
                    const Text('Total', style: TextStyle(fontWeight: FontWeight.w700)),
                    const Spacer(),
                    Text(
                      money(subtotal),
                      style: const TextStyle(
                        fontSize: 24,
                        color: Color(0xFF4C6FFF),
                        fontWeight: FontWeight.w800,
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 10),
                SizedBox(
                  width: double.infinity,
                  child: ElevatedButton(
                    style: ElevatedButton.styleFrom(
                      backgroundColor: const Color(0xFF4C6FFF),
                      foregroundColor: Colors.white,
                      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(14)),
                      padding: const EdgeInsets.symmetric(vertical: 14),
                    ),
                    onPressed: selectedItems.isEmpty
                        ? null
                        : () => Navigator.push(
                              context,
                              MaterialPageRoute<void>(
                                builder: (_) => PaymentDataScreen(
                                  items: selectedItems,
                                  totalPrice: subtotal,
                                ),
                              ),
                            ),
                    child: const Text('Ir a pago'),
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}

enum PaymentMethod { paypal, credit, wallet }

extension PaymentMethodX on PaymentMethod {
  String get label => this == PaymentMethod.paypal
      ? 'PayPal'
      : this == PaymentMethod.wallet
          ? 'Billetera'
          : 'Tarjeta';

  static PaymentMethod fromDb(String value) {
    switch (value.toLowerCase()) {
      case 'paypal':
        return PaymentMethod.paypal;
      case 'wallet':
      case 'billetera':
        return PaymentMethod.wallet;
      case 'credit':
      case 'tarjeta':
        return PaymentMethod.credit;
      default:
        return PaymentMethod.credit;
    }
  }
}

class PaymentDataScreen extends StatefulWidget {
  final List<CartItem> items;
  final double totalPrice;

  const PaymentDataScreen({
    super.key,
    required this.items,
    required this.totalPrice,
  });

  @override
  State<PaymentDataScreen> createState() => _PaymentDataScreenState();
}

class _PaymentDataScreenState extends State<PaymentDataScreen> {
  final db = DatabaseHelper.instance;
  final cardNumber = TextEditingController();
  final expiry = TextEditingController();
  final cvv = TextEditingController();
  final cardHolder = TextEditingController();
  final promo = TextEditingController(text: 'PROMO20-08');
  PaymentMethod method = PaymentMethod.credit;
  bool saveCard = true;
  bool guardando = false;

  @override
  void initState() {
    super.initState();
    _prefill();
  }

  @override
  void dispose() {
    cardNumber.dispose();
    expiry.dispose();
    cvv.dispose();
    cardHolder.dispose();
    promo.dispose();
    super.dispose();
  }

  Future<void> _prefill() async {
    final latest = await db.getLatestPaymentData();
    if (!mounted || latest == null) return;
    setState(() {
      cardNumber.text = latest.cardNumber;
      expiry.text = latest.expiryDate;
      cvv.text = latest.cvv;
      cardHolder.text = latest.cardHolder;
      promo.text = latest.promoCode;
      method = PaymentMethodX.fromDb(latest.paymentMethod);
      saveCard = latest.saveCard;
    });
  }

  Future<void> saveAndContinue() async {
    if (guardando) return;

    if (cardNumber.text.trim().isEmpty ||
        expiry.text.trim().isEmpty ||
        cvv.text.trim().isEmpty ||
        cardHolder.text.trim().isEmpty) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Completa todos los campos.')),
      );
      return;
    }

    setState(() => guardando = true);

    try {
      await db.saveCheckout(
        paymentData: PaymentData(
          totalPrice: widget.totalPrice,
          paymentMethod: method.label,
          cardNumber: cardNumber.text.trim(),
          expiryDate: expiry.text.trim(),
          cvv: cvv.text.trim(),
          cardHolder: cardHolder.text.trim(),
          saveCard: saveCard,
          promoCode: promo.text.trim().isEmpty ? 'PROMO20-08' : promo.text.trim(),
          updatedAt: DateTime.now(),
        ),
        items: widget.items,
      );

      if (!mounted) return;
      await Navigator.push(
        context,
        MaterialPageRoute<void>(builder: (_) => const SummaryScreen()),
      );
    } catch (e) {
      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text('Error al guardar: $e')),
      );
    } finally {
      if (mounted) {
        setState(() => guardando = false);
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        backgroundColor: Colors.transparent,
        centerTitle: true,
        title: const Text('Datos de pago'),
      ),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            const Text('Precio total'),
            const SizedBox(height: 4),
            Text(
              money(widget.totalPrice),
              style: const TextStyle(
                fontSize: 44,
                fontWeight: FontWeight.w800,
                color: Color(0xFF4C6FFF),
              ),
            ),
            const SizedBox(height: 14),
            Row(
              children: PaymentMethod.values
                  .map(
                    (m) => Expanded(
                      child: Padding(
                        padding: const EdgeInsets.only(right: 8),
                        child: ChoiceChip(
                          label: Text(m.label),
                          selected: method == m,
                          onSelected: (_) => setState(() => method = m),
                          selectedColor: const Color(0xFF4C6FFF),
                          labelStyle: TextStyle(
                            color: method == m ? Colors.white : const Color(0xFF4E5670),
                          ),
                        ),
                      ),
                    ),
                  )
                  .toList(),
            ),
            const SizedBox(height: 12),
            TextField(controller: cardNumber, decoration: input('Numero de tarjeta')),
            const SizedBox(height: 8),
            Row(
              children: [
                Expanded(child: TextField(controller: expiry, decoration: input('Fecha de vencimiento'))),
                const SizedBox(width: 8),
                Expanded(child: TextField(controller: cvv, decoration: input('Codigo CVV'))),
              ],
            ),
            const SizedBox(height: 8),
            TextField(controller: cardHolder, decoration: input('Titular de la tarjeta')),
            const SizedBox(height: 8),
            TextField(controller: promo, decoration: input('Codigo promocional')),
            const SizedBox(height: 6),
            SwitchListTile(
              contentPadding: EdgeInsets.zero,
              value: saveCard,
              activeThumbColor: const Color(0xFF4C6FFF),
              onChanged: (v) => setState(() => saveCard = v),
              title: const Text('Guardar tarjeta para futuras compras'),
            ),
            const SizedBox(height: 6),
            SizedBox(
              width: double.infinity,
              child: ElevatedButton(
                style: ElevatedButton.styleFrom(
                  backgroundColor: const Color(0xFF4C6FFF),
                  foregroundColor: Colors.white,
                  shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(14)),
                  padding: const EdgeInsets.symmetric(vertical: 14),
                ),
                onPressed: guardando ? null : saveAndContinue,
                child: Text(guardando ? 'Guardando...' : 'Confirmar y continuar'),
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class SummaryScreen extends StatefulWidget {
  const SummaryScreen({super.key});

  @override
  State<SummaryScreen> createState() => _SummaryScreenState();
}

class _SummaryScreenState extends State<SummaryScreen> {
  final db = DatabaseHelper.instance;
  late final Future<CheckoutRecord?> future = db.getLatestCheckout();

  @override
  Widget build(BuildContext context) {
    return FutureBuilder<CheckoutRecord?>(
      future: future,
      builder: (_, snap) {
        if (snap.connectionState == ConnectionState.waiting) {
          return const Scaffold(
            body: Center(child: CircularProgressIndicator()),
          );
        }
        final data = snap.data;
        if (data == null) {
          return const Scaffold(body: Center(child: Text('No hay compra guardada.')));
        }

        return Scaffold(
          appBar: AppBar(
            backgroundColor: Colors.transparent,
            centerTitle: true,
            title: const Text('Pago'),
          ),
          body: Padding(
            padding: const EdgeInsets.all(16),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Container(
                  width: double.infinity,
                  padding: const EdgeInsets.all(16),
                  decoration: BoxDecoration(
                    color: const Color(0xFF4C6FFF),
                    borderRadius: BorderRadius.circular(12),
                  ),
                  child: const Text(
                    'Descuento de \$50\nEn tu primera compra',
                    style: TextStyle(color: Colors.white, fontSize: 28, fontWeight: FontWeight.w800),
                  ),
                ),
                const SizedBox(height: 12),
                Text('Titular: ${data.paymentData.cardHolder}'),
                Text('Promo: ${data.paymentData.promoCode}'),
                const SizedBox(height: 12),
                const Text('Productos seleccionados', style: TextStyle(fontWeight: FontWeight.w700)),
                const SizedBox(height: 8),
                Expanded(
                  child: ListView.builder(
                    itemCount: data.items.length,
                    itemBuilder: (_, i) {
                      final item = data.items[i];
                      return ListTile(
                        contentPadding: EdgeInsets.zero,
                        title: Text(item.productName),
                        subtitle: Text('x${item.quantity}'),
                        trailing: Text(money(item.total)),
                      );
                    },
                  ),
                ),
                SizedBox(
                  width: double.infinity,
                  child: ElevatedButton(
                    style: ElevatedButton.styleFrom(
                      backgroundColor: const Color(0xFF4C6FFF),
                      foregroundColor: Colors.white,
                      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(14)),
                      padding: const EdgeInsets.symmetric(vertical: 14),
                    ),
                    onPressed: () => ScaffoldMessenger.of(context)
                        .showSnackBar(const SnackBar(content: Text('Pago realizado correctamente.'))),
                    child: Text('Pagar ${money(data.paymentData.totalPrice)}'),
                  ),
                ),
              ],
            ),
          ),
        );
      },
    );
  }
}

class SavedInfoScreen extends StatefulWidget {
  const SavedInfoScreen({super.key});

  @override
  State<SavedInfoScreen> createState() => _SavedInfoScreenState();
}

class _SavedInfoScreenState extends State<SavedInfoScreen> {
  final db = DatabaseHelper.instance;
  late final Future<_SavedInfoData> future = _load();

  Future<_SavedInfoData> _load() async {
    final cards = await db.getSavedCards();
    final checkouts = await db.getAllCheckouts();
    return _SavedInfoData(cards: cards, checkouts: checkouts);
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        backgroundColor: Colors.transparent,
        centerTitle: true,
        title: const Text('Informacion guardada'),
      ),
      body: FutureBuilder<_SavedInfoData>(
        future: future,
        builder: (_, snap) {
          if (!snap.hasData) {
            return const Center(child: CircularProgressIndicator());
          }

          final data = snap.data!;
          return ListView(
            padding: const EdgeInsets.all(16),
            children: [
              const Text(
                'Tarjetas guardadas',
                style: TextStyle(
                  fontSize: 18,
                  fontWeight: FontWeight.w800,
                  color: Color(0xFF31364C),
                ),
              ),
              const SizedBox(height: 8),
              if (data.cards.isEmpty)
                const _EmptyCard(text: 'No hay tarjetas guardadas.')
              else
                ...data.cards.map(
                  (card) => Padding(
                    padding: const EdgeInsets.only(bottom: 8),
                    child: Container(
                      padding: const EdgeInsets.all(12),
                      decoration: BoxDecoration(
                        color: Colors.white,
                        borderRadius: BorderRadius.circular(12),
                        border: Border.all(color: const Color(0xFFE8EBF8)),
                      ),
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Row(
                            children: [
                              const Icon(Icons.credit_card, size: 20),
                              const SizedBox(width: 8),
                              Expanded(
                                child: Text(
                                  card.maskedNumber,
                                  style: const TextStyle(
                                    fontWeight: FontWeight.w700,
                                  ),
                                ),
                              ),
                              Text(
                                card.paymentMethod,
                                style: const TextStyle(
                                  color: Color(0xFF4C6FFF),
                                  fontWeight: FontWeight.w700,
                                ),
                              ),
                            ],
                          ),
                          const SizedBox(height: 4),
                          Text(
                            'Titular: ${card.cardHolder}',
                            style: const TextStyle(color: Color(0xFF5C6278)),
                          ),
                          Text(
                            'Expira: ${card.expiryDate}   Guardada: ${_fmt(card.updatedAt)}',
                            style: const TextStyle(color: Color(0xFF5C6278)),
                          ),
                        ],
                      ),
                    ),
                  ),
                ),
              const SizedBox(height: 14),
              const Text(
                'Historial de compras',
                style: TextStyle(
                  fontSize: 18,
                  fontWeight: FontWeight.w800,
                  color: Color(0xFF31364C),
                ),
              ),
              const SizedBox(height: 8),
              if (data.checkouts.isEmpty)
                const _EmptyCard(text: 'No hay compras guardadas.')
              else
                ...data.checkouts.map(
                  (checkout) => Padding(
                    padding: const EdgeInsets.only(bottom: 8),
                    child: Container(
                      padding: const EdgeInsets.all(12),
                      decoration: BoxDecoration(
                        color: Colors.white,
                        borderRadius: BorderRadius.circular(12),
                        border: Border.all(color: const Color(0xFFE8EBF8)),
                      ),
                      child: Row(
                        children: [
                          const Icon(Icons.receipt_long_outlined, size: 20),
                          const SizedBox(width: 8),
                          Expanded(
                            child: Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                Text(
                                  '${checkout.items.length} producto(s) - ${checkout.paymentData.paymentMethod}',
                                  style: const TextStyle(
                                    fontWeight: FontWeight.w700,
                                  ),
                                ),
                                Text(
                                  _fmt(checkout.paymentData.updatedAt),
                                  style: const TextStyle(color: Color(0xFF5C6278)),
                                ),
                              ],
                            ),
                          ),
                          Text(
                            money(checkout.paymentData.totalPrice),
                            style: const TextStyle(
                              color: Color(0xFF4C6FFF),
                              fontWeight: FontWeight.w800,
                            ),
                          ),
                        ],
                      ),
                    ),
                  ),
                ),
            ],
          );
        },
      ),
    );
  }
}

class _SavedInfoData {
  final List<SavedCard> cards;
  final List<CheckoutRecord> checkouts;

  const _SavedInfoData({
    required this.cards,
    required this.checkouts,
  });
}

class _EmptyCard extends StatelessWidget {
  final String text;

  const _EmptyCard({required this.text});

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.all(14),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(12),
        border: Border.all(color: const Color(0xFFE8EBF8)),
      ),
      child: Text(
        text,
        style: const TextStyle(color: Color(0xFF616883)),
      ),
    );
  }
}

InputDecoration input(String hint) => InputDecoration(
      hintText: hint,
      filled: true,
      fillColor: Colors.white,
      border: OutlineInputBorder(
        borderRadius: BorderRadius.circular(12),
        borderSide: const BorderSide(color: Color(0xFFE8EBF8)),
      ),
      enabledBorder: OutlineInputBorder(
        borderRadius: BorderRadius.circular(12),
        borderSide: const BorderSide(color: Color(0xFFE8EBF8)),
      ),
      focusedBorder: OutlineInputBorder(
        borderRadius: BorderRadius.circular(12),
        borderSide: const BorderSide(color: Color(0xFF4C6FFF)),
      ),
    );

String _fmt(DateTime dt) {
  final dd = dt.day.toString().padLeft(2, '0');
  final mm = dt.month.toString().padLeft(2, '0');
  final yy = dt.year.toString();
  final hh = dt.hour.toString().padLeft(2, '0');
  final mi = dt.minute.toString().padLeft(2, '0');
  return '$dd/$mm/$yy $hh:$mi';
}

String money(double value) {
  final fixed = value.toStringAsFixed(2).split('.');
  final chars = fixed[0].split('').reversed.toList();
  final out = <String>[];
  for (var i = 0; i < chars.length; i++) {
    if (i > 0 && i % 3 == 0) out.add(',');
    out.add(chars[i]);
  }
  return '\$${out.reversed.join()}.${fixed[1]}';
}
