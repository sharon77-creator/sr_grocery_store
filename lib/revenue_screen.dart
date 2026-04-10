import 'package:flutter/material.dart';
import 'package:cloud_firestore/cloud_firestore.dart';

class RevenueScreen extends StatelessWidget {
  const RevenueScreen({super.key});

  @override
  Widget build(BuildContext context) {

    return Scaffold(
      backgroundColor: const Color(0xfff5f6fa),

      appBar: AppBar(
        elevation: 0,
        title: const Text("Revenue Report"),
      ),

      body: StreamBuilder<QuerySnapshot>(
        stream: FirebaseFirestore.instance.collection('orders').snapshots(),
        builder: (context, snapshot) {

          if (!snapshot.hasData) {
            return const Center(child: CircularProgressIndicator());
          }

          Map<String, double> revenueByDay = {};

          for (var doc in snapshot.data!.docs) {

            var data = doc.data() as Map<String, dynamic>;

            if (data['timestamp'] == null) continue;

            DateTime date = (data['timestamp'] as Timestamp).toDate();

            String key = "${date.day}-${date.month}-${date.year}";

            revenueByDay[key] =
                (revenueByDay[key] ?? 0) + (data['totalAmount'] ?? 0);
          }

          double totalRevenue = 0;

          for (var value in revenueByDay.values) {
            totalRevenue += value;
          }

          return Padding(
            padding: const EdgeInsets.all(16),

            child: Column(
              children: [

                /// TOTAL REVENUE CARD
                Container(
                  width: double.infinity,
                  padding: const EdgeInsets.all(20),
                  decoration: BoxDecoration(
                    gradient: const LinearGradient(
                      colors: [
                        Color(0xff6a1b9a),
                        Color(0xffab47bc),
                      ],
                    ),
                    borderRadius: BorderRadius.circular(20),
                    boxShadow: [
                      BoxShadow(
                        color: Colors.purple.withOpacity(.3),
                        blurRadius: 10,
                        offset: const Offset(0,6),
                      )
                    ],
                  ),

                  child: Column(
                    children: [

                      const Text(
                        "Total Revenue",
                        style: TextStyle(
                          color: Colors.white70,
                          fontSize: 16,
                        ),
                      ),

                      const SizedBox(height: 6),

                      Text(
                        "₹${totalRevenue.toStringAsFixed(0)}",
                        style: const TextStyle(
                          color: Colors.white,
                          fontSize: 32,
                          fontWeight: FontWeight.bold,
                        ),
                      ),
                    ],
                  ),
                ),

                const SizedBox(height: 20),

                /// LIST TITLE
                const Align(
                  alignment: Alignment.centerLeft,
                  child: Text(
                    "Daily Revenue",
                    style: TextStyle(
                      fontSize: 20,
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                ),

                const SizedBox(height: 10),

                /// REVENUE LIST
                Expanded(
                  child: ListView(
                    children: revenueByDay.entries.map((e) {

                      return Container(
                        margin: const EdgeInsets.only(bottom: 10),

                        decoration: BoxDecoration(
                          color: Colors.white,
                          borderRadius: BorderRadius.circular(16),
                          boxShadow: [
                            BoxShadow(
                              color: Colors.black.withOpacity(.05),
                              blurRadius: 8,
                              offset: const Offset(0,4),
                            )
                          ],
                        ),

                        child: ListTile(

                          leading: const CircleAvatar(
                            backgroundColor: Colors.green,
                            child: Icon(
                              Icons.currency_rupee,
                              color: Colors.white,
                            ),
                          ),

                          title: Text(
                            e.key,
                            style: const TextStyle(
                              fontWeight: FontWeight.bold,
                            ),
                          ),

                          subtitle: const Text("Revenue"),

                          trailing: Text(
                            "₹${e.value.toStringAsFixed(0)}",
                            style: const TextStyle(
                              fontSize: 18,
                              fontWeight: FontWeight.bold,
                              color: Colors.green,
                            ),
                          ),
                        ),
                      );

                    }).toList(),
                  ),
                ),

              ],
            ),
          );
        },
      ),
    );
  }
}