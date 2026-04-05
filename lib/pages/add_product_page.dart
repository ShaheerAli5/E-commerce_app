import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:uuid/uuid.dart';
import '../services/hive_service.dart';
import '../models/product.dart';
import '../main.dart';

class AddProductPage extends StatefulWidget {
  @override
  _AddProductPageState createState() => _AddProductPageState();
}

class _AddProductPageState extends State<AddProductPage> {
  final _formKey = GlobalKey<FormState>();
  String title = '';
  String description = '';
  String price = '';
  bool loading = false;

  @override
  Widget build(BuildContext context) {
    final hive = Provider.of<HiveService>(context);
    final auth = Provider.of<AuthService>(context);
    return Scaffold(
      appBar: AppBar(title: Text('Add Product')),
      body: Padding(
        padding: const EdgeInsets.all(16.0),
        child: Form(
          key: _formKey,
          child: Column(
            children: [
              TextFormField(
                decoration: InputDecoration(labelText: 'Title'),
                onSaved: (v) => title = v ?? '',
                validator: (v) => v == null || v.isEmpty ? 'required' : null,
              ),
              TextFormField(
                decoration: InputDecoration(labelText: 'Description'),
                onSaved: (v) => description = v ?? '',
                validator: (v) => v == null || v.isEmpty ? 'required' : null,
              ),
              TextFormField(
                decoration: InputDecoration(labelText: 'Price'),
                keyboardType: TextInputType.numberWithOptions(decimal: true),
                onSaved: (v) => price = v ?? '',
                validator: (v) => v == null || v.isEmpty ? 'required' : null,
              ),
              SizedBox(height: 20),
              ElevatedButton(
                onPressed: loading
                    ? null
                    : () async {
                        if (!_formKey.currentState!.validate()) return;
                        _formKey.currentState!.save();
                        setState(() => loading = true);
                        final p = Product(
                          id: Uuid().v4(),
                          title: title,
                          description: description,
                          price: double.parse(price),
                          ownerId: auth.user!.id,
                        );
                        await hive.addProduct(p);
                        setState(() => loading = false);
                        Navigator.pop(context);
                      },
                child: Text('Add'),
              )
            ],
          ),
        ),
      ),
    );
  }
}
