import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../services/hive_service.dart';
import '../main.dart';
import 'add_product_page.dart';
import 'product_detail_page.dart';
import '../widgets/product_card.dart';
import '../widgets/primary_button.dart';
import 'profile_page.dart';

class HomePage extends StatefulWidget {
  @override
  _HomePageState createState() => _HomePageState();
}

class _HomePageState extends State<HomePage> {
  int _selectedIndex = 0;

  @override
  Widget build(BuildContext context) {
    final hive = Provider.of<HiveService>(context);
    final auth = Provider.of<AuthService>(context);
    final products = hive.getAvailableProducts();

    Widget buildDashboard() {
      return SingleChildScrollView(
        padding: EdgeInsets.only(bottom: 80),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Padding(
              padding:
                  const EdgeInsets.symmetric(horizontal: 16.0, vertical: 12),
              child: Row(
                children: [
                  Expanded(
                    child: TextField(
                      decoration: InputDecoration(
                          prefixIcon: Icon(Icons.search),
                          hintText: 'Search products, categories...'),
                      onSubmitted: (q) {},
                    ),
                  ),
                  SizedBox(width: 12),
                  CircleAvatar(child: Icon(Icons.person)),
                ],
              ),
            ),
            SizedBox(height: 8),
            Container(
              height: 120,
              child: ListView(
                scrollDirection: Axis.horizontal,
                padding: EdgeInsets.symmetric(horizontal: 12),
                children: [
                  _buildCategoryChip('Electronics'),
                  _buildCategoryChip('Home'),
                  _buildCategoryChip('Fashion'),
                  _buildCategoryChip('Toys'),
                  _buildCategoryChip('Books'),
                ],
              ),
            ),
            SizedBox(height: 12),
            Padding(
                padding: const EdgeInsets.symmetric(horizontal: 16.0),
                child: Text('Recommended',
                    style: Theme.of(context).textTheme.titleLarge)),
            SizedBox(height: 8),
            ListView.builder(
              physics: NeverScrollableScrollPhysics(),
              shrinkWrap: true,
              itemCount: products.length,
              itemBuilder: (context, idx) {
                final p = products[idx];
                return ProductCard(
                  product: p,
                  isOwner: p.ownerId == auth.user?.id,
                  onTap: () => Navigator.push(
                      context,
                      MaterialPageRoute(
                          builder: (_) => ProductDetailPage(productId: p.id))),
                );
              },
            ),
            SizedBox(height: 12),
          ],
        ),
      );
    }

    Widget buildSell() {
      return Center(
        child: Padding(
          padding: const EdgeInsets.all(24.0),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              Icon(Icons.add_shopping_cart,
                  size: 64, color: Theme.of(context).primaryColor),
              SizedBox(height: 12),
              Text('Sell an item',
                  style: Theme.of(context).textTheme.titleLarge),
              SizedBox(height: 8),
              Text('Create your listing and reach buyers quickly.',
                  textAlign: TextAlign.center),
              SizedBox(height: 16),
              PrimaryButton(
                  label: 'Create listing',
                  onPressed: () => Navigator.push(context,
                      MaterialPageRoute(builder: (_) => AddProductPage()))),
            ],
          ),
        ),
      );
    }

    Widget buildChat() {
      return Center(child: Text('Messages — chat coming soon'));
    }

    // Profile moved to its own page

    List<Widget> _pages = [
      buildDashboard(),
      buildSell(),
      buildChat(),
      ProfilePage()
    ];

    return Scaffold(
      body: SafeArea(child: _pages[_selectedIndex]),
      floatingActionButton: FloatingActionButton.extended(
        onPressed: () => Navigator.push(
            context, MaterialPageRoute(builder: (_) => AddProductPage())),
        icon: Icon(Icons.add),
        label: Text('Sell'),
      ),
      floatingActionButtonLocation: FloatingActionButtonLocation.centerDocked,
      bottomNavigationBar: BottomNavigationBar(
        currentIndex: _selectedIndex,
        onTap: (i) => setState(() => _selectedIndex = i),
        selectedItemColor: Colors.black,
        unselectedItemColor: Colors.black,
        backgroundColor: Colors.white,
        items: [
          BottomNavigationBarItem(icon: Icon(Icons.home), label: 'Home'),
          BottomNavigationBarItem(icon: Icon(Icons.storefront), label: 'Sell'),
          BottomNavigationBarItem(
              icon: Icon(Icons.chat_bubble_outline), label: 'Chat'),
          BottomNavigationBarItem(
              icon: Icon(Icons.person_outline), label: 'Profile'),
        ],
      ),
    );
  }

  Widget _buildCategoryChip(String label) {
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 6.0),
      child:
          Chip(label: Text(label), backgroundColor: Colors.white, elevation: 3),
    );
  }
}
