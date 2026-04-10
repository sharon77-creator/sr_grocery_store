import 'dart:async';
import 'package:flutter/material.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import 'products_screen.dart';
import 'cart_screen.dart';
import 'order_history_screen.dart';
import 'cart_manager.dart';
import 'login_screen.dart';
import 'profile_screen.dart'; // ✅ added

class HomeScreen extends StatefulWidget {
  const HomeScreen({super.key});

  @override
  State<HomeScreen> createState() => _HomeScreenState();
}

class _HomeScreenState extends State<HomeScreen> {

  String searchQuery = "";

  final PageController _pageController = PageController();
  int _currentPage = 0;

  Timer? _bannerTimer;

  List<QueryDocumentSnapshot> allCategories = [];

  final List<Map<String, String>> banners = [
    {"title": "Fresh Fruits", "subtitle": "Up to 20% OFF"},
    {"title": "Daily Essentials", "subtitle": "Best Prices Guaranteed"},
    {"title": "Organic Vegetables", "subtitle": "Farm Fresh Quality"},
  ];

  @override
  void initState() {
    super.initState();
    _loadCart();
    _loadCategories();

    _bannerTimer = Timer.periodic(
      const Duration(seconds: 3),
          (Timer timer) {
        if (!mounted) return;

        if (_currentPage < banners.length - 1) {
          _currentPage++;
        } else {
          _currentPage = 0;
        }

        _pageController.animateToPage(
          _currentPage,
          duration: const Duration(milliseconds: 500),
          curve: Curves.easeInOut,
        );
      },
    );
  }

  Future<void> _loadCategories() async {
    var snapshot = await FirebaseFirestore.instance
        .collection('categories')
        .get();

    setState(() {
      allCategories = snapshot.docs;
    });
  }

  @override
  void dispose() {
    _bannerTimer?.cancel();
    _pageController.dispose();
    super.dispose();
  }

  Future<void> _loadCart() async {
    await CartManager.loadCart();
  }

  Future<void> logout(BuildContext context) async {
    await FirebaseAuth.instance.signOut();

    if (!mounted) return;

    Navigator.pushAndRemoveUntil(
      context,
      MaterialPageRoute(
        builder: (_) => const LoginScreen(),
      ),
          (route) => false,
    );
  }

  @override
  Widget build(BuildContext context) {

    var filteredCategories = allCategories.where((doc) {
      var data = doc.data() as Map<String, dynamic>;
      String name = data['name']
          .toString()
          .toLowerCase();

      return name.contains(searchQuery.toLowerCase());
    }).toList();

    return Scaffold(
      appBar: AppBar(
        elevation: 0,
        automaticallyImplyLeading: false,
        flexibleSpace: Container(
          decoration: const BoxDecoration(
            gradient: LinearGradient(
              colors: [
                Color(0xFF2E7D32),
                Color(0xFF66BB6A),
              ],
            ),
          ),
        ),
        title: Row(
          children: [
            ClipRRect(
              borderRadius: BorderRadius.circular(8),
              child: Image.asset(
                'assets/logo.png',
                height: 38,
                width: 38,
                fit: BoxFit.cover,
              ),
            ),
            const SizedBox(width: 10),

            /// FIXED OVERFLOW
            const Expanded(
              child: Text(
                "SR Grocery Store",
                overflow: TextOverflow.ellipsis,
                style: TextStyle(
                  fontWeight: FontWeight.bold,
                  fontSize: 18,
                  color: Colors.white,
                ),
              ),
            ),
          ],
        ),

        actions: [

          /// PROFILE
          IconButton(
            tooltip: "Profile",
            icon: const Icon(Icons.person, color: Colors.white),
            onPressed: () {
              Navigator.push(
                context,
                MaterialPageRoute(
                  builder: (_) => const ProfileScreen(),
                ),
              );
            },
          ),

          /// ORDERS
          IconButton(
            tooltip: "My Orders",
            icon: const Icon(Icons.receipt_long, color: Colors.white),
            onPressed: () {
              Navigator.push(
                context,
                MaterialPageRoute(
                  builder: (context) => const OrderHistoryScreen(),
                ),
              );
            },
          ),

          /// CART
          IconButton(
            tooltip: "Cart",
            icon: const Icon(Icons.shopping_cart, color: Colors.white),
            onPressed: () {
              Navigator.push(
                context,
                MaterialPageRoute(
                  builder: (context) => const CartScreen(),
                ),
              );
            },
          ),

          /// LOGOUT
          IconButton(
            tooltip: "Logout",
            icon: const Icon(Icons.logout, color: Colors.white),
            onPressed: () => logout(context),
          ),
        ],
      ),

      body: allCategories.isEmpty
          ? const Center(child: CircularProgressIndicator())
          : Column(
        children: [

          Padding(
            padding: const EdgeInsets.all(12),
            child: TextField(
              decoration: InputDecoration(
                hintText: "Search categories...",
                prefixIcon: const Icon(Icons.search),
                border: OutlineInputBorder(
                  borderRadius: BorderRadius.circular(12),
                ),
              ),
              onChanged: (value) {
                setState(() {
                  searchQuery = value;
                });
              },
            ),
          ),

          Expanded(
            child: filteredCategories.isEmpty
                ? const Center(
              child: Text(
                "No matching categories",
                style: TextStyle(fontSize: 16),
              ),
            )
                : GridView.builder(
              padding: const EdgeInsets.all(12),
              itemCount: filteredCategories.length,
              gridDelegate:
              const SliverGridDelegateWithFixedCrossAxisCount(
                crossAxisCount: 2,
                crossAxisSpacing: 10,
                mainAxisSpacing: 10,
                childAspectRatio: 0.9,
              ),
              itemBuilder: (context, index) {

                var category =
                filteredCategories[index].data()
                as Map<String, dynamic>;

                return GestureDetector(
                  onTap: () {
                    Navigator.push(
                      context,
                      MaterialPageRoute(
                        builder: (context) =>
                            ProductsScreen(
                              categoryName:
                              category['name'],
                            ),
                      ),
                    );
                  },
                  child: Card(
                    elevation: 4,
                    shape:
                    RoundedRectangleBorder(
                      borderRadius:
                      BorderRadius.circular(
                          12),
                    ),
                    child: Column(
                      children: [
                        Expanded(
                          child: ClipRRect(
                            borderRadius:
                            const BorderRadius.vertical(
                              top:
                              Radius.circular(
                                  12),
                            ),
                            child: Image.asset(
                              'assets/${category['image']}',
                              fit: BoxFit.cover,
                              width:
                              double.infinity,
                            ),
                          ),
                        ),
                        const SizedBox(height: 8),
                        Text(
                          category['name'],
                          style:
                          const TextStyle(
                            fontWeight:
                            FontWeight.bold,
                            fontSize: 16,
                          ),
                        ),
                        const SizedBox(height: 8),
                      ],
                    ),
                  ),
                );
              },
            ),
          ),
        ],
      ),
    );
  }
}