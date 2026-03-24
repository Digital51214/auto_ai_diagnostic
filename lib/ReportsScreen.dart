import 'package:flutter/material.dart';
class Reportsscreen extends StatefulWidget {
  const Reportsscreen({super.key});

  @override
  State<Reportsscreen> createState() => _ReportsscreenState();
}

class _ReportsscreenState extends State<Reportsscreen> {
  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Color(0xff01010D),
      body: SafeArea(
        child: Padding(
          padding: const EdgeInsets.only(right: 15.0,left: 15),
          child: Column(
            children: [
              SizedBox(height: 10,),
              Align(
                alignment: Alignment.centerLeft,
                child: Text("Reports",style: TextStyle(
                  fontWeight: FontWeight.bold,
                  fontSize: 25,
                  color: Colors.white,
                ),
                ),
              ),
              SizedBox(height: 10,),
              reportCard('Report #0251', '19 feb 2026  _ 10:42', 'Warning', Colors.yellow, 'Issue Detected'),
              reportCard('Report #0251', '19 feb 2026  _ 10:42', 'Healthy', Colors.green, 'Healthy'),
              reportCard('Report #0251', '19 feb 2026  _ 10:42', 'Issue Detected', Colors.red, 'Issue Detected'),
              reportCard('Report #0251', '19 feb 2026  _ 10:42', 'Issue Detected', Colors.red, 'Issue Detected'),

            ],
          ),
        ),
      ),
    );
  }
}
Widget reportCard(String reportTitle, String reportDate, String status, Color statusColor, String statusText) {
  return Container(
    margin: EdgeInsets.symmetric(vertical: 8, horizontal: 0),
    padding: EdgeInsets.all(12),
    decoration: BoxDecoration(
      color: statusColor.withOpacity(0.2),
      borderRadius: BorderRadius.circular(12),
    ),
    child: Row(
      mainAxisAlignment: MainAxisAlignment.spaceBetween,
      children: [
        Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              reportTitle,
              style: TextStyle(color: Colors.white, fontSize: 18, fontWeight: FontWeight.bold),
            ),
            Text(
              reportDate,
              style: TextStyle(color: Colors.white70, fontSize: 14),
            ),
          ],
        ),
        Container(
          height: 30,
          decoration: BoxDecoration(
            color: Colors.amber.withOpacity(0.2),
            borderRadius: BorderRadius.circular(5)
          ),
          child: Padding(
            padding: const EdgeInsets.symmetric(horizontal: 4.0),
            child: Row(
              children: [
                Icon(
                  Icons.warning,
                  color: statusColor,
                  size: 13,
                ),
                SizedBox(width: 8),
                Text(
                  statusText,
                  style: TextStyle(color: statusColor, fontSize: 11),
                ),
              ],
            ),
          ),
        ),
      ],
    ),
  );
}

