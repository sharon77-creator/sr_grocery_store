import 'package:flutter/material.dart';
import 'package:cloud_firestore/cloud_firestore.dart';

class ViewOrdersScreen extends StatelessWidget {
  final bool todayOnly;

  const ViewOrdersScreen({super.key, this.todayOnly = false});

  bool isToday(DateTime date) {
    DateTime now = DateTime.now();
    return date.year == now.year &&
        date.month == now.month &&
        date.day == now.day;
  }

  Color statusColor(String status) {
    switch (status) {
      case "Pending":
        return Colors.orange;
      case "Accepted":
        return Colors.blue;
      case "Delivered":
        return Colors.green;
      case "Cancelled":
        return Colors.red;
      default:
        return Colors.grey;
    }
  }

  /// SAFE NUMBER CONVERTER
  double parseAmount(dynamic value) {
    if (value is int) return value.toDouble();
    if (value is double) return value;
    if (value is String) return double.tryParse(value) ?? 0;
    return 0;
  }

  int parseQty(dynamic value) {
    if (value is int) return value;
    if (value is String) return int.tryParse(value) ?? 0;
    return 0;
  }

  /// UPDATE ORDER STATUS
  Future<void> updateStatus(String orderId, String status) async {
    await FirebaseFirestore.instance
        .collection('orders')
        .doc(orderId)
        .update({
      "status": status,
    });
  }

  @override
  Widget build(BuildContext context) {

    return Scaffold(
      appBar: AppBar(
        title: Text(todayOnly ? "Today's Orders" : "All Orders"),
      ),

      body: StreamBuilder<QuerySnapshot>(
        stream: FirebaseFirestore.instance
            .collection('orders')
            .orderBy('timestamp', descending: true)
            .snapshots(),
        builder: (context, snapshot) {

          if (!snapshot.hasData) {
            return const Center(child: CircularProgressIndicator());
          }

          var orders = snapshot.data!.docs;

          /// FILTER TODAY
          if (todayOnly) {
            orders = orders.where((doc) {

              var data = doc.data() as Map<String, dynamic>;

              if (data['timestamp'] == null) return false;

              DateTime orderDate =
              (data['timestamp'] as Timestamp).toDate();

              return isToday(orderDate);

            }).toList();
          }

          if (orders.isEmpty) {
            return const Center(
              child: Text(
                "No Orders Found",
                style: TextStyle(fontSize: 16),
              ),
            );
          }

          return ListView.builder(
            padding: const EdgeInsets.all(12),
            itemCount: orders.length,
            itemBuilder: (context, index) {

              var data = orders[index].data() as Map<String, dynamic>;

              String status = data['status'] ?? "Pending";

              double totalAmount = parseAmount(data['totalAmount']);

              return Card(
                elevation: 4,
                margin: const EdgeInsets.only(bottom: 12),
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(12),
                ),

                child: Padding(
                  padding: const EdgeInsets.all(14),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [

                      /// HEADER
                      Row(
                        mainAxisAlignment:
                        MainAxisAlignment.spaceBetween,
                        children: [

                          Text(
                            "Order #${orders[index].id.substring(0,6)}",
                            style: const TextStyle(
                              fontWeight: FontWeight.bold,
                              fontSize: 16,
                            ),
                          ),

                          Container(
                            padding: const EdgeInsets.symmetric(
                                horizontal: 10, vertical: 4),
                            decoration: BoxDecoration(
                              color:
                              statusColor(status).withOpacity(.15),
                              borderRadius:
                              BorderRadius.circular(20),
                            ),
                            child: Text(
                              status,
                              style: TextStyle(
                                color: statusColor(status),
                                fontWeight: FontWeight.bold,
                              ),
                            ),
                          ),
                        ],
                      ),

                      const SizedBox(height: 8),

                      /// CUSTOMER
                      Text("Customer: ${data['userName'] ?? "Unknown"}"),

                      const SizedBox(height: 6),

                      /// ITEMS
                      if (data['items'] != null)
                        Column(
                          crossAxisAlignment:
                          CrossAxisAlignment.start,
                          children:
                          (data['items'] as List).map((item) {

                            int qty = parseQty(item['quantity']);

                            return Text(
                                "• ${item['name']}  x$qty");
                          }).toList(),
                        ),

                      const SizedBox(height: 8),

                      /// TOTAL
                      Text(
                        "Total: ₹${totalAmount.toStringAsFixed(0)}",
                        style: const TextStyle(
                          fontWeight: FontWeight.bold,
                        ),
                      ),

                      const SizedBox(height: 10),

                      /// ORDER CONTROL BUTTONS
                      Row(
                        children: [

                          if (status == "Pending")
                            ElevatedButton(
                              onPressed: () {
                                updateStatus(
                                    orders[index].id, "Accepted");
                              },
                              child: const Text("Accept"),
                            ),

                          const SizedBox(width: 8),

                          if (status == "Accepted")
                            ElevatedButton(
                              onPressed: () {
                                updateStatus(
                                    orders[index].id, "Delivered");
                              },
                              child: const Text("Deliver"),
                            ),

                          const SizedBox(width: 8),

                          if (status != "Delivered" &&
                              status != "Cancelled")
                            ElevatedButton(
                              style: ElevatedButton.styleFrom(
                                backgroundColor: Colors.red,
                              ),
                              onPressed: () {
                                updateStatus(
                                    orders[index].id, "Cancelled");
                              },
                              child: const Text("Cancel"),
                            ),
                        ],
                      ),
                    ],
                  ),
                ),
              );
            },
          );
        },
      ),
    );
  }
}