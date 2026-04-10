import 'package:flutter/material.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import 'manage_products_screen.dart';
import 'view_orders_screen.dart';
import 'login_screen.dart';
import 'users_screen.dart';
import 'revenue_screen.dart';
import 'profile_screen.dart';
import 'revenue_chart.dart';
import 'admin_suggestions_screen.dart';

class AdminDashboard extends StatelessWidget {
  const AdminDashboard({super.key});

  bool isToday(DateTime date) {
    final now = DateTime.now();
    return date.year == now.year &&
        date.month == now.month &&
        date.day == now.day;
  }

  Widget sectionTitle(String text) {
    return Align(
      alignment: Alignment.centerLeft,
      child: Padding(
        padding: const EdgeInsets.only(top: 24, bottom: 12),
        child: Text(
          text,
          style: const TextStyle(
              fontSize: 22,
              fontWeight: FontWeight.bold,
              letterSpacing: .5),
        ),
      ),
    );
  }

  Widget dashboardCard({
    required IconData icon,
    required String title,
    required Widget value,
    required Color bg,
    required Color iconColor,
    VoidCallback? onTap,
  }) {
    return InkWell(
      borderRadius: BorderRadius.circular(20),
      onTap: onTap,
      child: Container(
        padding: const EdgeInsets.all(18),
        decoration: BoxDecoration(
          color: bg,
          borderRadius: BorderRadius.circular(20),
          boxShadow: [
            BoxShadow(
              color: Colors.black.withOpacity(.08),
              blurRadius: 12,
              offset: const Offset(0, 6),
            )
          ],
        ),
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            CircleAvatar(
              radius: 26,
              backgroundColor: iconColor.withOpacity(.2),
              child: Icon(icon, color: iconColor),
            ),
            const SizedBox(height: 10),
            Text(title,
                textAlign: TextAlign.center,
                style: const TextStyle(fontWeight: FontWeight.w600)),
            const SizedBox(height: 6),
            value
          ],
        ),
      ),
    );
  }

  /// TOP PRODUCTS
  Widget topProductsChart() {
    return StreamBuilder<QuerySnapshot>(
      stream: FirebaseFirestore.instance.collection('orders').snapshots(),
      builder: (context, snapshot) {
        if (!snapshot.hasData) return const SizedBox();

        Map<String, int> sales = {};

        for (var doc in snapshot.data!.docs) {
          var data = doc.data() as Map<String, dynamic>;

          if (data['items'] == null) continue;

          for (var item in data['items']) {
            String name = item['name'] ?? "Unknown";
            int qty = item['quantity'] ?? 0;

            sales[name] = (sales[name] ?? 0) + qty;
          }
        }

        var sorted = sales.entries.toList()
          ..sort((a, b) => b.value.compareTo(a.value));

        var top5 = sorted.take(5).toList();

        return Container(
          padding: const EdgeInsets.all(18),
          decoration: BoxDecoration(
            color: Colors.white,
            borderRadius: BorderRadius.circular(20),
            boxShadow: [
              BoxShadow(
                color: Colors.black.withOpacity(.05),
                blurRadius: 10,
                offset: const Offset(0, 4),
              )
            ],
          ),
          child: Column(
            children: [
              const Text(
                "🔥 Top 5 Products",
                style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold),
              ),
              const SizedBox(height: 12),

              ...top5.asMap().entries.map((entry) {

                int index = entry.key;
                var product = entry.value;

                return ListTile(
                  contentPadding: EdgeInsets.zero,
                  title: Text(
                    product.key,
                    style: const TextStyle(fontWeight: FontWeight.bold),
                  ),
                  subtitle: Text("${product.value} sold"),
                  trailing: Row(
                    mainAxisSize: MainAxisSize.min,
                    children: [

                      if (index == 0)
                        const Icon(
                          Icons.workspace_premium,
                          color: Colors.amber,
                        ),

                      const SizedBox(width: 8),

                      Container(
                        padding: const EdgeInsets.symmetric(
                            horizontal: 10, vertical: 4),
                        decoration: BoxDecoration(
                          color: Colors.green.shade100,
                          borderRadius: BorderRadius.circular(20),
                        ),
                        child: Text(
                          "#${index + 1}",
                          style: const TextStyle(fontWeight: FontWeight.bold),
                        ),
                      ),
                    ],
                  ),
                );
              })
            ],
          ),
        );
      },
    );
  }

  /// LOW STOCK
  Widget lowStockPanel() {
    return StreamBuilder<QuerySnapshot>(
      stream: FirebaseFirestore.instance
          .collection('products')
          .where('stock', isLessThanOrEqualTo: 5)
          .snapshots(),
      builder: (context, snapshot) {

        if (!snapshot.hasData || snapshot.data!.docs.isEmpty) {
          return const SizedBox();
        }

        var products = snapshot.data!.docs;

        return Container(
          padding: const EdgeInsets.all(18),
          decoration: BoxDecoration(
            color: Colors.orange.shade50,
            borderRadius: BorderRadius.circular(20),
          ),
          child: Column(
            children: [

              const Text(
                "⚠ Low Stock Products",
                style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold),
              ),

              const SizedBox(height: 10),

              ...products.map((p) {

                var data = p.data() as Map<String, dynamic>;

                return ListTile(
                  leading: const Icon(Icons.warning, color: Colors.orange),
                  title: Text(data['name']),
                  trailing: Text("${data['stock']} left"),
                );

              })
            ],
          ),
        );
      },
    );
  }

  @override
  Widget build(BuildContext context) {

    return Scaffold(

      backgroundColor: const Color(0xfff5f6fa),

      appBar: AppBar(
        elevation: 0,
        title: const Text("SR Grocery Store"),
        actions: [

          IconButton(
              icon: const Icon(Icons.person),
              onPressed: () {
                Navigator.push(
                    context,
                    MaterialPageRoute(
                        builder: (_) => const ProfileScreen()));
              }),

          IconButton(
              icon: const Icon(Icons.logout),
              onPressed: () async {

                await FirebaseAuth.instance.signOut();

                Navigator.pushAndRemoveUntil(
                    context,
                    MaterialPageRoute(
                        builder: (_) => const LoginScreen()),
                        (route) => false);
              }),
        ],
      ),

      body: SingleChildScrollView(
        padding: const EdgeInsets.all(16),

        child: Column(
          children: [

            /// ⭐ HELLO ADMIN HEADER
            Container(
              padding: const EdgeInsets.all(22),
              decoration: BoxDecoration(
                gradient: const LinearGradient(
                  colors: [
                    Color(0xff2e7d32),
                    Color(0xff66bb6a)
                  ],
                ),
                borderRadius: BorderRadius.circular(22),
                boxShadow: [
                  BoxShadow(
                    color: Colors.green.withOpacity(.35),
                    blurRadius: 12,
                    offset: const Offset(0,6),
                  )
                ],
              ),

              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [

                  const Text(
                    "👋 Hello Admin",
                    style: TextStyle(
                        color: Colors.white,
                        fontSize: 22,
                        fontWeight: FontWeight.bold),
                  ),

                  const SizedBox(height: 6),

                  const Text(
                    "Welcome back! Manage your grocery store dashboard easily.",
                    style: TextStyle(
                        color: Colors.white70),
                  ),

                  const SizedBox(height: 16),

                  Row(
                    children: [

                      Container(
                        padding: const EdgeInsets.symmetric(
                            horizontal: 14,
                            vertical: 8),
                        decoration: BoxDecoration(
                          color: Colors.white.withOpacity(.2),
                          borderRadius: BorderRadius.circular(30),
                        ),
                        child: const Text(
                          "🛒 Store Control",
                          style: TextStyle(
                              color: Colors.white,
                              fontWeight: FontWeight.w600),
                        ),
                      ),

                    ],
                  )
                ],
              ),
            ),

            sectionTitle("Overview"),

            GridView.count(
              crossAxisCount: 2,
              crossAxisSpacing: 14,
              mainAxisSpacing: 14,
              shrinkWrap: true,
              physics: const NeverScrollableScrollPhysics(),
              children: [

                /// USERS
                StreamBuilder<QuerySnapshot>(
                  stream: FirebaseFirestore.instance.collection('users').snapshots(),
                  builder: (context, snapshot) {
                    if (!snapshot.hasData) return const SizedBox();
                    int totalUsers = snapshot.data!.docs.length;

                    return dashboardCard(
                      icon: Icons.people,
                      title: "Total Users",
                      bg: Colors.blue.shade50,
                      iconColor: Colors.blue,
                      value: Text("$totalUsers",
                          style: const TextStyle(
                              fontSize: 26,
                              fontWeight: FontWeight.bold)),
                      onTap: () {
                        Navigator.push(
                          context,
                          MaterialPageRoute(
                              builder: (_) => const UsersScreen()),
                        );
                      },
                    );
                  },
                ),

                /// TOTAL ORDERS
                StreamBuilder<QuerySnapshot>(
                  stream: FirebaseFirestore.instance.collection('orders').snapshots(),
                  builder: (context, snapshot) {

                    if (!snapshot.hasData) return const SizedBox();

                    int totalOrders = snapshot.data!.docs.length;

                    return dashboardCard(
                      icon: Icons.shopping_bag,
                      title: "Total Orders",
                      bg: Colors.green.shade50,
                      iconColor: Colors.green,
                      value: Text("$totalOrders",
                          style: const TextStyle(
                              fontSize: 26,
                              fontWeight: FontWeight.bold)),
                      onTap: () {
                        Navigator.push(
                          context,
                          MaterialPageRoute(
                              builder: (_) => const ViewOrdersScreen()),
                        );
                      },
                    );
                  },
                ),

                /// TODAY ORDERS
                StreamBuilder<QuerySnapshot>(
                  stream: FirebaseFirestore.instance.collection('orders').snapshots(),
                  builder: (context, snapshot) {

                    if (!snapshot.hasData) return const SizedBox();

                    int todayOrders =
                        snapshot.data!.docs.where((doc) {

                          var data = doc.data()
                          as Map<String, dynamic>;

                          if (data['timestamp'] == null)
                            return false;

                          DateTime orderDate =
                          (data['timestamp']
                          as Timestamp)
                              .toDate();

                          return isToday(orderDate);

                        }).length;

                    return dashboardCard(
                      icon: Icons.today,
                      title: "Today's Orders",
                      bg: Colors.orange.shade50,
                      iconColor: Colors.orange,
                      value: Text("$todayOrders",
                          style: const TextStyle(
                              fontSize: 26,
                              fontWeight: FontWeight.bold)),
                      onTap: () {
                        Navigator.push(
                          context,
                          MaterialPageRoute(
                              builder: (_) =>
                              const ViewOrdersScreen(
                                todayOnly: true,
                              )),
                        );
                      },
                    );
                  },
                ),

                /// TODAY REVENUE
                StreamBuilder<QuerySnapshot>(
                  stream: FirebaseFirestore.instance.collection('orders').snapshots(),
                  builder: (context, snapshot) {

                    if (!snapshot.hasData) return const SizedBox();

                    double todayRevenue = 0;

                    for (var doc
                    in snapshot.data!.docs) {

                      var data = doc.data()
                      as Map<String, dynamic>;

                      if (data['timestamp'] == null)
                        continue;

                      DateTime orderDate =
                      (data['timestamp']
                      as Timestamp)
                          .toDate();

                      if (isToday(orderDate)) {

                        todayRevenue +=
                            (data['totalAmount'] ?? 0)
                                .toDouble();
                      }
                    }

                    return dashboardCard(
                      icon: Icons.currency_rupee,
                      title: "Today's Revenue",
                      bg: Colors.purple.shade50,
                      iconColor: Colors.purple,
                      value: Text(
                        "₹${todayRevenue.toStringAsFixed(0)}",
                        style: const TextStyle(
                            fontSize: 26,
                            fontWeight: FontWeight.bold),
                      ),
                      onTap: () {
                        Navigator.push(
                          context,
                          MaterialPageRoute(
                              builder: (_) =>
                              const RevenueScreen()),
                        );
                      },
                    );
                  },
                ),
              ],
            ),

            sectionTitle("Top Products"),
            topProductsChart(),

            sectionTitle("Stock Alerts"),
            lowStockPanel(),

            sectionTitle("Management"),

            ElevatedButton.icon(
              icon: const Icon(Icons.inventory),
              label: const Text("Manage Products"),
              style: ElevatedButton.styleFrom(
                  minimumSize: const Size.fromHeight(48)),
              onPressed: () {
                Navigator.push(
                  context,
                  MaterialPageRoute(
                      builder: (_) =>
                      const ManageProductsScreen()),
                );
              },
            ),

            const SizedBox(height: 10),

            ElevatedButton.icon(
              icon: const Icon(Icons.receipt_long),
              label: const Text("View Orders"),
              style: ElevatedButton.styleFrom(
                  minimumSize: const Size.fromHeight(48)),
              onPressed: () {
                Navigator.push(
                  context,
                  MaterialPageRoute(
                      builder: (_) =>
                      const ViewOrdersScreen()),
                );
              },
            ),

            const SizedBox(height: 10),

            /// ⭐ NEW BUTTON ADDED
            ElevatedButton.icon(
              icon: const Icon(Icons.feedback),
              label: const Text("Customer Suggestions"),
              style: ElevatedButton.styleFrom(
                  minimumSize: const Size.fromHeight(48)),
              onPressed: () {
                Navigator.push(
                  context,
                  MaterialPageRoute(
                      builder: (_) =>
                      const AdminSuggestionsScreen()),
                );
              },
            ),

            const SizedBox(height: 30),
          ],
        ),
      ),
    );
  }
}