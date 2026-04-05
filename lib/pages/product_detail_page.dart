import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:uuid/uuid.dart';
import '../services/hive_service.dart';
import '../models/order.dart';
import '../main.dart';
import '../widgets/primary_button.dart';

class ProductDetailPage extends StatefulWidget {
  final String productId;
  ProductDetailPage({required this.productId});
  @override
  _ProductDetailPageState createState() => _ProductDetailPageState();
}

class _ProductDetailPageState extends State<ProductDetailPage> {
  bool loading = false;

  @override
  Widget build(BuildContext context) {
    final hive = Provider.of<HiveService>(context);
    final auth = Provider.of<AuthService>(context);
    final p = hive.getAllProducts().firstWhere((x) => x.id == widget.productId);
    return Scaffold(
      appBar: AppBar(title: Text(p.title)),
      body: SingleChildScrollView(
        child: Padding(
          padding: const EdgeInsets.all(16.0),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Container(
                height: 260,
                decoration: BoxDecoration(
                    borderRadius: BorderRadius.circular(12),
                    color: Colors.grey[200]),
                child: Center(
                    child:
                        Icon(Icons.image, size: 96, color: Colors.grey[500])),
              ),
              SizedBox(height: 12),
              Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  Expanded(
                      child: Text(p.title,
                          style: TextStyle(
                              fontSize: 20, fontWeight: FontWeight.w800))),
                  Text('\$${p.price.toStringAsFixed(2)}',
                      style:
                          TextStyle(fontSize: 20, fontWeight: FontWeight.w800)),
                ],
              ),
              SizedBox(height: 8),
              Row(children: [
                Icon(Icons.verified, color: Colors.green, size: 18),
                SizedBox(width: 6),
                Text('Seller verified')
              ]),
              SizedBox(height: 12),
              Text(p.description, style: TextStyle(color: Colors.black87)),
              SizedBox(height: 20),
              if (p.isSold)
                Container(
                    padding: EdgeInsets.all(12),
                    decoration: BoxDecoration(
                        color: Colors.red.withOpacity(0.08),
                        borderRadius: BorderRadius.circular(8)),
                    child: Text('This item has been sold',
                        style: TextStyle(color: Colors.red)))
              else if (p.ownerId == auth.user?.id)
                Container(
                    padding: EdgeInsets.all(12),
                    decoration: BoxDecoration(
                        color: Colors.grey.withOpacity(0.06),
                        borderRadius: BorderRadius.circular(8)),
                    child: Text('This is your listing'))
              else
                PrimaryButton(
                  label: 'Buy securely',
                  loading: loading,
                  onPressed: () async {
                    final confirmed = await showDialog<bool>(
                        context: context,
                        builder: (_) {
                          String card = '';
                          return AlertDialog(
                            title: Text('Secure payment (simulated)'),
                            content: Column(
                              mainAxisSize: MainAxisSize.min,
                              children: [
                                Text(
                                    'We never store card details. This simulates a secure checkout.'),
                                SizedBox(height: 8),
                                TextField(
                                    decoration: InputDecoration(
                                        labelText: 'Card number'),
                                    keyboardType: TextInputType.number,
                                    onChanged: (v) => card = v),
                              ],
                            ),
                            actions: [
                              TextButton(
                                  onPressed: () =>
                                      Navigator.pop(context, false),
                                  child: Text('Cancel')),
                              ElevatedButton(
                                  onPressed: () {
                                    if (card.trim().length < 12) return;
                                    Navigator.pop(context, true);
                                  },
                                  child: Text('Pay'))
                            ],
                          );
                        });

                    if (confirmed != true) return;
                    setState(() => loading = true);
                    final order = Order(
                      id: Uuid().v4(),
                      productId: p.id,
                      buyerId: auth.user!.id,
                      createdAt: DateTime.now(),
                      amount: p.price,
                    );
                    await hive.addOrder(order);
                    await hive.markProductSold(p.id);
                    setState(() => loading = false);
                    ScaffoldMessenger.of(context).showSnackBar(SnackBar(
                        content: Text('Purchase complete (simulated)')));
                    Navigator.pop(context);
                  },
                )
            ],
          ),
        ),
      ),
    );
  }
}
