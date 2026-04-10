import 'package:flutter/material.dart';
import 'cart_manager.dart';

class ProductDetailScreen extends StatelessWidget {
  final Map<String, dynamic> product;

  const ProductDetailScreen({super.key, required this.product});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: Text(product['name'])),
      body: Column(
        children: [
          Expanded(
            child: Image.asset(
              'assets/${product['image']}',
              fit: BoxFit.cover,
              width: double.infinity,
            ),
          ),
          const SizedBox(height: 20),
          Text(
            product['name'],
            style: const TextStyle(
              fontSize: 20,
              fontWeight: FontWeight.bold,
            ),
          ),
          Text("₹ ${product['price']}"),
          const SizedBox(height: 20),
          ElevatedButton(
            onPressed: () {
              CartManager.addToCart(product);
              Navigator.pop(context);
            },
            child: const Text("Add to Cart"),
          ),
          const SizedBox(height: 20),
        ],
      ),
    );
  }
}
