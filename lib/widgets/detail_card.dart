import 'package:flutter/material.dart';

class DetailCard extends StatelessWidget {
  final String title;
  final String amount;
  final String time;
  final Color bgColor;
  final Color amountColor;
  final VoidCallback onDelete;

  const DetailCard({
    super.key,
    required this.title,
    required this.amount,
    required this.time,
    required this.bgColor,
    required this.amountColor,
    required this.onDelete,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: bgColor,
        borderRadius: BorderRadius.circular(12),
      ),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: [
          Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(title, style: const TextStyle(fontSize: 16)),
              const SizedBox(height: 4),
              Text(time, style: const TextStyle(color: Colors.grey)),
            ],
          ),
          Row(
            children: [
              Text(amount,
                  style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold, color: amountColor)),
              IconButton(
                icon: const Icon(Icons.delete, color: Colors.black54),
                onPressed: onDelete,
              )
            ],
          )
        ],
      ),
    );
  }
}
