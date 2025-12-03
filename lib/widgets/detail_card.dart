import 'package:flutter/material.dart';

class DetailCard extends StatelessWidget {
  final String title;
  final String amount;
  final Color bgColor;
  final Color amountColor;

  const DetailCard({
    Key? key,
    required this.title,
    required this.amount,
    required this.bgColor,
    required this.amountColor,
  }) : super(key: key);

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: EdgeInsets.all(18),
      decoration: BoxDecoration(
        borderRadius: BorderRadius.circular(12),
        color: bgColor,
      ),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: [
          Text(title, style: TextStyle(fontSize: 16)),
          Text(
            amount,
            style: TextStyle(fontSize: 16, color: amountColor, fontWeight: FontWeight.bold),
          ),
        ],
      ),
    );
  }
}
