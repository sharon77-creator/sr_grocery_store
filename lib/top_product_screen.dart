import 'package:flutter/material.dart';

class TopProductScreen extends StatelessWidget {
  final String product;
  final int sales;

  const TopProductScreen({
    super.key,
    required this.product,
    required this.sales,
  });

  @override
  Widget build(BuildContext context) {

    return Scaffold(
      appBar: AppBar(title: const Text("Top Product")),
      body: Center(
        child: TweenAnimationBuilder(
          duration: const Duration(seconds: 1),
          tween: Tween(begin: 0.0, end: 1.0),
          builder: (context, value, child) {

            return Transform.scale(
              scale: value as double,
              child: child,
            );
          },
          child: Card(
            elevation: 10,
            child: Padding(
              padding: const EdgeInsets.all(30),
              child: Column(
                mainAxisSize: MainAxisSize.min,
                children: [

                  const Icon(Icons.star, size: 50, color: Colors.orange),

                  const SizedBox(height: 10),

                  Text(
                    product,
                    style: const TextStyle(
                      fontSize: 22,
                      fontWeight: FontWeight.bold,
                    ),
                  ),

                  const SizedBox(height: 6),

                  Text("$sales sold"),
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }
}