import 'package:flutter/material.dart';

class DetailCard extends StatelessWidget {
  final String title;
  final String category;
  final String amount;
  final String time;
  final Color bgColor;
  final Color amountColor;
  final VoidCallback onDelete;

  const DetailCard({
    super.key,
    required this.title,
    required this.category,
    required this.amount,
    required this.time,
    required this.bgColor,
    required this.amountColor,
    required this.onDelete,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.all(14),
      decoration: BoxDecoration(
        color: bgColor,
        borderRadius: BorderRadius.circular(14),
      ),
      child: Row(
        children: [
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  category,
                  style: const TextStyle(fontSize: 14, fontWeight: FontWeight.w800),
                ),
                const SizedBox(height: 4),
                Text(
                  title.isEmpty ? "메모 없음" : title,
                  style: TextStyle(fontSize: 13, color: Colors.grey.shade800),
                ),
                const SizedBox(height: 4),
                Text(time, style: const TextStyle(color: Colors.grey, fontSize: 12)),
              ],
            ),
          ),
          const SizedBox(width: 10),
          Column(
            crossAxisAlignment: CrossAxisAlignment.end,
            children: [
              Text(
                amount,
                style: TextStyle(
                  fontSize: 17,
                  fontWeight: FontWeight.w900,
                  color: amountColor,
                ),
              ),
              IconButton(
                icon: const Icon(Icons.delete_outline, color: Colors.black54),
                onPressed: onDelete,
              )
            ],
          ),
        ],
      ),
    );
  }
}
