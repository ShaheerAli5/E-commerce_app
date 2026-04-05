import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:uuid/uuid.dart';

import 'services/hive_service.dart';
import 'models/user.dart';
import 'pages/login_page.dart';
import 'pages/register_page.dart';
import 'pages/home_page.dart';
import 'theme.dart';

import 'dart:convert';
import 'package:crypto/crypto.dart';

void main() async {
  WidgetsFlutterBinding.ensureInitialized();
  final hive = HiveService();
  await hive.init();
  runApp(MyApp(hiveService: hive));
}

class MyApp extends StatelessWidget {
  final HiveService hiveService;
  const MyApp({Key? key, required this.hiveService}) : super(key: key);

  @override
  Widget build(BuildContext context) {
    return MultiProvider(
      providers: [
        Provider<HiveService>.value(value: hiveService),
        ChangeNotifierProvider<AuthService>(
            create: (_) => AuthService(hiveService: hiveService)),
      ],
      child: MaterialApp(
        title: 'Hive E-commerce Offline',
        theme: AppTheme.lightTheme,
        home: Consumer<AuthService>(builder: (context, auth, _) {
          if (auth.user == null) return LoginPage();
          return HomePage();
        }),
        routes: {
          '/login': (_) => LoginPage(),
          '/register': (_) => RegisterPage(),
          '/home': (_) => HomePage(),
        },
      ),
    );
  }
}

class AuthService extends ChangeNotifier {
  final HiveService hiveService;
  User? user;

  AuthService({required this.hiveService});

  String _hashPassword(String password, String salt) {
    final bytes = utf8.encode(password + salt);
    final digest = sha256.convert(bytes);
    return digest.toString();
  }

  Future<String> register(String username, String password) async {
    final existing = hiveService.getUserByUsername(username);
    if (existing != null) return 'Username taken';
    final salt = Uuid().v4();
    final hash = _hashPassword(password, salt);
    final id = Uuid().v4();
    final u = User(id: id, username: username, passwordHash: hash, salt: salt);
    await hiveService.addUser(u);
    user = u;
    notifyListeners();
    return 'OK';
  }

  Future<String> login(String username, String password) async {
    final u = hiveService.getUserByUsername(username);
    if (u == null) return 'User not found';
    final hash = _hashPassword(password, u.salt);
    if (hash != u.passwordHash) return 'Invalid credentials';
    user = u;
    notifyListeners();
    return 'OK';
  }

  void logout() {
    user = null;
    notifyListeners();
  }
}
