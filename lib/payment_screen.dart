import 'package:flutter/material.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'cart_manager.dart';

class PaymentScreen extends StatefulWidget {
  final List<Map<String, dynamic>> cartItems;
  final double totalPrice;

  const PaymentScreen({
    super.key,
    required this.cartItems,
    required this.totalPrice,
  });

  @override
  State<PaymentScreen> createState() => _PaymentScreenState();
}

class _PaymentScreenState extends State<PaymentScreen> {
  String selectedPayment = "Cash";
  bool isLoading = false;

  String? selectedPickupTime;

  /// STOCK REDUCTION
  Future<void> reduceStockAfterOrder() async {
    for (var item in widget.cartItems) {
      if (item['productId'] == null) continue;

      String productId = item['productId'];

      var productRef =
      FirebaseFirestore.instance.collection('products').doc(productId);

      var productDoc = await productRef.get();

      if (productDoc.exists) {
        int currentStock = productDoc['stock'] ?? 0;
        int orderedQty = item['quantity'] ?? 0;

        int newStock = currentStock - orderedQty;
        if (newStock < 0) newStock = 0;

        await productRef.update({'stock': newStock});
      }
    }
  }

  Future<void> placeOrder() async {

    /// PICKUP TIME VALIDATION
    if (selectedPickupTime == null) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text("Please select pickup time")),
      );
      return;
    }

    if (widget.cartItems.isEmpty || isLoading) return;

    setState(() => isLoading = true);

    try {

      /// SAFE USER CHECK
      final user = FirebaseAuth.instance.currentUser;

      if (user == null) {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(content: Text("User not logged in")),
        );
        setState(() => isLoading = false);
        return;
      }

      String userId = user.uid;

      await reduceStockAfterOrder();

      await FirebaseFirestore.instance.collection('orders').add({
        'userId': userId,
        'items': widget.cartItems,
        'totalAmount': widget.totalPrice,
        'status': 'Pending',
        'paymentMethod': selectedPayment,
        'paymentStatus': selectedPayment == "Cash" ? "Pending" : "Paid",
        'orderType': "Store Pickup",
        'pickupTime': selectedPickupTime,
        'timestamp': FieldValue.serverTimestamp(),
      });

      await CartManager.clearCart();

      if (!mounted) return;

      Navigator.popUntil(context, (route) => route.isFirst);

      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text("Order Placed Successfully!"),
        ),
      );

    } catch (e) {

      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text("Error placing order: $e"),
        ),
      );

    } finally {

      if (mounted) {
        setState(() => isLoading = false);
      }

    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: const Color(0xFFF3EEF8),
      appBar: AppBar(
        elevation: 0,
        backgroundColor: const Color(0xFFF3EEF8),
        foregroundColor: Colors.black,
        title: Row(
          children: [
            Image.asset(
              'assets/logo.png',
              height: 32,
            ),
            const SizedBox(width: 8),
            const Text(
              "SR Grocery Store",
              style: TextStyle(fontWeight: FontWeight.bold),
            ),
          ],
        ),
      ),
      body: SafeArea(
        child: SingleChildScrollView(
          padding: const EdgeInsets.all(20),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [

              /// TOTAL AMOUNT
              Center(
                child: Column(
                  children: [
                    Text(
                      "Total Amount",
                      style: TextStyle(
                        fontSize: 16,
                        color: Colors.grey.shade600,
                      ),
                    ),
                    const SizedBox(height: 8),
                    Text(
                      "₹ ${widget.totalPrice}",
                      style: const TextStyle(
                        fontSize: 34,
                        fontWeight: FontWeight.bold,
                      ),
                    ),
                  ],
                ),
              ),

              const SizedBox(height: 40),

              /// PICKUP TIME
              const Text(
                "Select Pickup Time",
                style: TextStyle(
                  fontSize: 18,
                  fontWeight: FontWeight.bold,
                ),
              ),

              const SizedBox(height: 15),

              DropdownButtonFormField<String>(
                value: selectedPickupTime,
                hint: const Text("Choose pickup time"),
                decoration: const InputDecoration(
                  border: OutlineInputBorder(),
                ),
                items: [
                  "Today Evening (6PM - 8PM)",
                  "Tomorrow Morning (9AM - 11AM)",
                  "Tomorrow Afternoon (1PM - 3PM)",
                  "Tomorrow Evening (6PM - 8PM)"
                ].map((time) {
                  return DropdownMenuItem(
                    value: time,
                    child: Text(time),
                  );
                }).toList(),
                onChanged: (value) {
                  setState(() {
                    selectedPickupTime = value;
                  });
                },
              ),

              const SizedBox(height: 40),

              const Text(
                "Select Payment Method",
                style: TextStyle(
                  fontSize: 18,
                  fontWeight: FontWeight.bold,
                ),
              ),

              const SizedBox(height: 20),

              RadioListTile(
                activeColor: Colors.deepPurple,
                value: "Cash",
                groupValue: selectedPayment,
                title: const Text(
                  "Cash on Pickup",
                  style: TextStyle(fontSize: 16),
                ),
                onChanged: (value) {
                  setState(() => selectedPayment = value!);
                },
              ),

              RadioListTile(
                activeColor: Colors.deepPurple,
                value: "UPI",
                groupValue: selectedPayment,
                title: const Text(
                  "Pay via UPI QR",
                  style: TextStyle(fontSize: 16),
                ),
                onChanged: (value) {
                  setState(() => selectedPayment = value!);
                },
              ),

              if (selectedPayment == "UPI") ...[
                const SizedBox(height: 20),
                Center(
                  child: Column(
                    children: [
                      const Text(
                        "Scan this QR to Pay",
                        style: TextStyle(
                          fontWeight: FontWeight.bold,
                        ),
                      ),
                      const SizedBox(height: 15),
                      Image.asset(
                        'assets/upi_qr.png',
                        height: 200,
                      ),
                      const SizedBox(height: 10),
                      Text(
                        "Amount: ₹ ${widget.totalPrice}",
                        style: const TextStyle(
                          fontWeight: FontWeight.bold,
                        ),
                      ),
                    ],
                  ),
                ),
              ],

              const SizedBox(height: 40),

              Container(
                padding: const EdgeInsets.all(20),
                decoration: BoxDecoration(
                  color: Colors.white,
                  borderRadius: BorderRadius.circular(24),
                  boxShadow: [
                    BoxShadow(
                      color: Colors.black.withOpacity(0.05),
                      blurRadius: 10,
                      offset: const Offset(0, 6),
                    )
                  ],
                ),
                child: Column(
                  children: [

                    Row(
                      mainAxisAlignment: MainAxisAlignment.spaceBetween,
                      children: [
                        const Text(
                          "Order Summary",
                          style: TextStyle(
                            fontWeight: FontWeight.bold,
                            fontSize: 16,
                          ),
                        ),
                        Text(
                          "₹ ${widget.totalPrice}",
                          style: const TextStyle(
                            fontWeight: FontWeight.bold,
                            fontSize: 18,
                          ),
                        ),
                      ],
                    ),

                    const SizedBox(height: 15),

                    Row(
                      children: [
                        const Icon(Icons.store),
                        const SizedBox(width: 8),
                        const Text("Store Pickup"),
                        const Spacer(),
                        Container(
                          padding: const EdgeInsets.symmetric(
                              horizontal: 12, vertical: 6),
                          decoration: BoxDecoration(
                            color: selectedPayment == "Cash"
                                ? Colors.orange.shade100
                                : Colors.green.shade100,
                            borderRadius: BorderRadius.circular(20),
                          ),
                          child: Text(
                            selectedPayment,
                            style: TextStyle(
                              fontWeight: FontWeight.bold,
                              color: selectedPayment == "Cash"
                                  ? Colors.orange
                                  : Colors.green,
                            ),
                          ),
                        ),
                      ],
                    ),

                    const SizedBox(height: 25),

                    SizedBox(
                      width: double.infinity,
                      height: 55,
                      child: ElevatedButton(
                        style: ElevatedButton.styleFrom(
                          backgroundColor: const Color(0xFF6A1B9A),
                          foregroundColor: Colors.white,
                          shape: RoundedRectangleBorder(
                            borderRadius: BorderRadius.circular(16),
                          ),
                          elevation: 8,
                          shadowColor: Colors.deepPurple,
                        ),
                        onPressed: isLoading ? null : placeOrder,
                        child: isLoading
                            ? const CircularProgressIndicator(
                          color: Colors.white,
                        )
                            : const Text(
                          "Place Order Securely",
                          style: TextStyle(
                            fontSize: 17,
                            fontWeight: FontWeight.bold,
                            letterSpacing: 0.5,
                          ),
                        ),
                      ),
                    ),
                  ],
                ),
              ),

              const SizedBox(height: 40),
            ],
          ),
        ),
      ),
    );
  }
}