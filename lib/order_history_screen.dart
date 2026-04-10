import 'package:flutter/material.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart';

class OrderHistoryScreen extends StatelessWidget {
  const OrderHistoryScreen({super.key});

  Widget statusStep(String title, bool done) {
    return Row(
      children: [
        Icon(
          done ? Icons.check_circle : Icons.radio_button_unchecked,
          color: done ? Colors.green : Colors.grey,
          size: 20,
        ),
        const SizedBox(width: 6),
        Text(title),
      ],
    );
  }

  @override
  Widget build(BuildContext context) {

    String userId = FirebaseAuth.instance.currentUser!.uid;

    return Scaffold(
      appBar: AppBar(
        elevation: 2,
        title: Row(
          children: [
            ClipRRect(
              borderRadius: BorderRadius.circular(8),
              child: Image.asset(
                'assets/logo.png',
                height: 35,
                width: 35,
                fit: BoxFit.cover,
              ),
            ),
            const SizedBox(width: 10),
            const Text(
              "SR Grocery Store",
              style: TextStyle(
                fontWeight: FontWeight.bold,
                fontSize: 18,
              ),
            ),
          ],
        ),
      ),

      body: StreamBuilder<QuerySnapshot>(
        stream: FirebaseFirestore.instance
            .collection('orders')
            .where('userId', isEqualTo: userId)
            .snapshots(),
        builder: (context, snapshot) {

          if (snapshot.connectionState == ConnectionState.waiting) {
            return const Center(child: CircularProgressIndicator());
          }

          if (!snapshot.hasData || snapshot.data!.docs.isEmpty) {
            return const Center(
              child: Text(
                "No Orders Found",
                style: TextStyle(fontSize: 18),
              ),
            );
          }

          var orders = snapshot.data!.docs;

          /// SORT BY DATE
          orders.sort((a, b) {
            Timestamp? t1 = (a.data() as Map<String, dynamic>)['timestamp'];
            Timestamp? t2 = (b.data() as Map<String, dynamic>)['timestamp'];

            DateTime d1 = t1?.toDate() ?? DateTime.now();
            DateTime d2 = t2?.toDate() ?? DateTime.now();

            return d2.compareTo(d1);
          });

          return ListView.builder(
            padding: const EdgeInsets.all(12),
            itemCount: orders.length,
            itemBuilder: (context, index) {

              var order = orders[index].data() as Map<String, dynamic>;

              Timestamp? timestamp = order['timestamp'];

              DateTime date =
              timestamp != null ? timestamp.toDate() : DateTime.now();

              String formattedDate =
                  "${date.day}-${date.month}-${date.year}";

              String status = order['status'] ?? "Pending";

              String statusText;
              Color statusColor;

              switch (status) {

                case "Accepted":
                  statusText = "Admin Accepted Order";
                  statusColor = Colors.blue;
                  break;

                case "Delivered":
                  statusText = "Ready for Pickup";
                  statusColor = Colors.green;
                  break;

                case "Cancelled":
                  statusText = "Order Cancelled";
                  statusColor = Colors.red;
                  break;

                default:
                  statusText = "Waiting for Admin Approval";
                  statusColor = Colors.orange;
              }

              return Card(
                elevation: 4,
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(12),
                ),
                margin: const EdgeInsets.symmetric(vertical: 8),
                child: Padding(
                  padding: const EdgeInsets.all(16),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [

                      Row(
                        mainAxisAlignment:
                        MainAxisAlignment.spaceBetween,
                        children: [
                          const Text(
                            "Order Details",
                            style: TextStyle(
                              fontWeight: FontWeight.bold,
                              fontSize: 16,
                            ),
                          ),
                          Text(
                            formattedDate,
                            style: const TextStyle(color: Colors.grey),
                          ),
                        ],
                      ),

                      const SizedBox(height: 12),

                      Text(
                        "Total: ₹ ${order['totalAmount']}",
                        style: const TextStyle(fontSize: 15),
                      ),

                      const SizedBox(height: 4),

                      Text("Payment: ${order['paymentMethod']}"),

                      const SizedBox(height: 12),

                      /// PRODUCT LIST
                      if (order['items'] != null)
                        Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            const Text(
                              "Products:",
                              style: TextStyle(fontWeight: FontWeight.bold),
                            ),
                            const SizedBox(height: 6),
                            ...List.generate(order['items'].length, (i) {
                              var item = order['items'][i];
                              return Text(
                                "• ${item['name']}  x${item['quantity']}",
                                style: const TextStyle(fontSize: 14),
                              );
                            }),
                          ],
                        ),

                      const SizedBox(height: 12),

                      /// STATUS BADGE
                      Row(
                        children: [
                          const Text(
                            "Status: ",
                            style: TextStyle(fontWeight: FontWeight.bold),
                          ),
                          Container(
                            padding: const EdgeInsets.symmetric(
                                horizontal: 10, vertical: 4),
                            decoration: BoxDecoration(
                              color: statusColor.withOpacity(.2),
                              borderRadius: BorderRadius.circular(20),
                            ),
                            child: Text(
                              statusText,
                              style: TextStyle(
                                color: statusColor,
                                fontWeight: FontWeight.bold,
                              ),
                            ),
                          ),
                        ],
                      ),

                      const SizedBox(height: 14),

                      /// ORDER TRACKER
                      const Text(
                        "Order Progress",
                        style: TextStyle(
                          fontWeight: FontWeight.bold,
                        ),
                      ),

                      const SizedBox(height: 8),

                      statusStep("Order Placed", true),

                      statusStep(
                          "Accepted",
                          status == "Accepted" ||
                              status == "Delivered"),

                      statusStep(
                          "Ready for Pickup",
                          status == "Delivered"),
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