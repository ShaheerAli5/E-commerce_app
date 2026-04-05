import 'dart:typed_data';
import 'dart:convert';
import 'package:flutter_secure_storage/flutter_secure_storage.dart';
import 'package:hive_flutter/hive_flutter.dart';
import 'package:hive/hive.dart';
import 'package:uuid/uuid.dart';
import '../models/user.dart';
import '../models/product.dart';
import '../models/order.dart';

class HiveService {
  static const String _keyStorage = 'hive_key_v1';
  final FlutterSecureStorage _secureStorage = const FlutterSecureStorage();

  static const String usersBox = 'users_box';
  static const String productsBox = 'products_box';
  static const String ordersBox = 'orders_box';

  Future<void> init() async {
    await Hive.initFlutter();
    Hive.registerAdapter(UserAdapter());
    Hive.registerAdapter(ProductAdapter());
    Hive.registerAdapter(OrderAdapter());

    // get or generate encryption key
    var base64Key = await _secureStorage.read(key: _keyStorage);
    Uint8List key;
    if (base64Key == null) {
      key = Uint8List.fromList(Hive.generateSecureKey());
      await _secureStorage.write(
          key: _keyStorage, value: base64KeyFromUint8List(key));
    } else {
      key = uint8ListFromBase64(base64Key);
    }

    await Hive.openBox<User>(usersBox, encryptionCipher: HiveAesCipher(key));
    await Hive.openBox<Product>(productsBox,
        encryptionCipher: HiveAesCipher(key));
    await Hive.openBox<Order>(ordersBox, encryptionCipher: HiveAesCipher(key));

    // Seed some dummy products for first run so home screen isn't empty
    if (_products.isEmpty) {
      final uuid = Uuid();
      await addProduct(Product(
          id: uuid.v4(),
          title: 'Vintage Camera',
          description: 'Classic film camera in working condition',
          price: 129.99,
          ownerId: 'system'));
      await addProduct(Product(
          id: uuid.v4(),
          title: 'Leather Jacket',
          description: 'Gently used leather jacket, size M',
          price: 79.50,
          ownerId: 'system'));
      await addProduct(Product(
          id: uuid.v4(),
          title: 'Wooden Coffee Table',
          description: 'Solid wood, handmade coffee table',
          price: 199.00,
          ownerId: 'system'));
    }
  }

  String base64KeyFromUint8List(Uint8List bytes) => base64Encode(bytes);
  Uint8List uint8ListFromBase64(String b64) => base64Decode(b64);

  // User helpers
  Box<User> get _users => Hive.box<User>(usersBox);
  Box<Product> get _products => Hive.box<Product>(productsBox);
  Box<Order> get _orders => Hive.box<Order>(ordersBox);

  Future<void> addUser(User user) async => await _users.put(user.id, user);
  User? getUserByUsername(String username) {
    for (var u in _users.values) {
      if (u.username == username) return u;
    }
    return null;
  }

  // Products
  Future<void> addProduct(Product p) async => await _products.put(p.id, p);
  List<Product> getAllProducts() => _products.values.toList();
  List<Product> getAvailableProducts() =>
      _products.values.where((p) => !p.isSold).toList();
  List<Product> getProductsByOwner(String ownerId) =>
      _products.values.where((p) => p.ownerId == ownerId).toList();
  Future<void> markProductSold(String id) async {
    final p = _products.get(id);
    if (p != null) {
      p.isSold = true;
      await p.save();
    }
  }

  // Orders
  Future<void> addOrder(Order o) async => await _orders.put(o.id, o);
  List<Order> getOrdersByBuyer(String buyerId) =>
      _orders.values.where((o) => o.buyerId == buyerId).toList();
}
