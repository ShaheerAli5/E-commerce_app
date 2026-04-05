import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../main.dart';
import '../widgets/primary_button.dart';

class LoginPage extends StatefulWidget {
  @override
  _LoginPageState createState() => _LoginPageState();
}

class _LoginPageState extends State<LoginPage> {
  final _formKey = GlobalKey<FormState>();
  String username = '';
  String password = '';
  bool loading = false;

  @override
  Widget build(BuildContext context) {
    final auth = Provider.of<AuthService>(context);
    return Scaffold(
      body: SafeArea(
        child: Column(
          children: [
            Container(
              height: 200,
              width: double.infinity,
              decoration: BoxDecoration(
                gradient: LinearGradient(
                    colors: [Color(0xFF4B7CF3), Color(0xFF7B61FF)]),
                borderRadius: BorderRadius.only(
                    bottomLeft: Radius.circular(20),
                    bottomRight: Radius.circular(20)),
              ),
              child: Center(
                child: Column(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    Icon(Icons.storefront, size: 56, color: Colors.white),
                    SizedBox(height: 8),
                    Text('Hive Marketplace',
                        style: TextStyle(
                            color: Colors.white,
                            fontSize: 20,
                            fontWeight: FontWeight.w700)),
                    SizedBox(height: 6),
                    Text('Buy and sell with confidence',
                        style: TextStyle(color: Colors.white70)),
                  ],
                ),
              ),
            ),
            SizedBox(height: 20),
            Padding(
              padding: const EdgeInsets.symmetric(horizontal: 20.0),
              child: Card(
                child: Padding(
                  padding: const EdgeInsets.all(16.0),
                  child: Form(
                    key: _formKey,
                    child: Column(
                      children: [
                        TextFormField(
                          decoration: InputDecoration(
                              prefixIcon: Icon(Icons.person),
                              hintText: 'Username or email'),
                          onSaved: (v) => username = v ?? '',
                          validator: (v) =>
                              v == null || v.isEmpty ? 'required' : null,
                        ),
                        SizedBox(height: 12),
                        TextFormField(
                          decoration: InputDecoration(
                              prefixIcon: Icon(Icons.lock),
                              hintText: 'Password'),
                          obscureText: true,
                          onSaved: (v) => password = v ?? '',
                          validator: (v) =>
                              v == null || v.isEmpty ? 'required' : null,
                        ),
                        SizedBox(height: 18),
                        PrimaryButton(
                          label: 'Sign in securely',
                          loading: loading,
                          onPressed: () async {
                            if (!_formKey.currentState!.validate()) return;
                            _formKey.currentState!.save();
                            setState(() => loading = true);
                            final res = await auth.login(username, password);
                            setState(() => loading = false);
                            if (res == 'OK')
                              Navigator.pushReplacementNamed(context, '/home');
                            else
                              ScaffoldMessenger.of(context)
                                  .showSnackBar(SnackBar(content: Text(res)));
                          },
                        ),
                        SizedBox(height: 8),
                        TextButton(
                            onPressed: () =>
                                Navigator.pushNamed(context, '/register'),
                            child: Text('Create an account')),
                        TextButton(
                            onPressed: () => ScaffoldMessenger.of(context)
                                .showSnackBar(SnackBar(
                                    content: Text(
                                        'Password reset flow (placeholder)'))),
                            child: Text('Forgot password?')),
                      ],
                    ),
                  ),
                ),
              ),
            )
          ],
        ),
      ),
    );
  }
}
