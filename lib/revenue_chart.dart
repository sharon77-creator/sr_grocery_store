import 'package:flutter/material.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:fl_chart/fl_chart.dart';

class RevenueChart extends StatelessWidget {
  const RevenueChart({super.key});

  @override
  Widget build(BuildContext context) {

    return StreamBuilder<QuerySnapshot>(
      stream: FirebaseFirestore.instance.collection('orders').snapshots(),
      builder: (context, snapshot) {

        if (!snapshot.hasData) {
          return const Center(child: CircularProgressIndicator());
        }

        Map<int, double> revenueByDay = {};

        for (var doc in snapshot.data!.docs) {

          var data = doc.data() as Map<String, dynamic>;

          if (data['timestamp'] == null) continue;

          DateTime date = (data['timestamp'] as Timestamp).toDate();

          int day = date.day;

          revenueByDay[day] =
              (revenueByDay[day] ?? 0) + (data['totalAmount'] ?? 0);
        }

        List<FlSpot> spots = [];

        revenueByDay.forEach((day, revenue) {
          spots.add(FlSpot(day.toDouble(), revenue));
        });

        return Container(
          height: 250,
          padding: const EdgeInsets.all(16),
          decoration: BoxDecoration(
            color: Colors.white,
            borderRadius: BorderRadius.circular(20),
          ),
          child: LineChart(
            LineChartData(
              borderData: FlBorderData(show: false),

              gridData: FlGridData(show: true),

              titlesData: FlTitlesData(
                bottomTitles: AxisTitles(
                  sideTitles: SideTitles(showTitles: true),
                ),
                leftTitles: AxisTitles(
                  sideTitles: SideTitles(showTitles: true),
                ),
              ),

              lineBarsData: [
                LineChartBarData(
                  spots: spots,
                  isCurved: true,
                  color: Colors.green,
                  barWidth: 4,
                  dotData: FlDotData(show: true),
                )
              ],
            ),
          ),
        );
      },
    );
  }
}