import 'package:flutter/material.dart';
import '../models/fee.dart';

class FeeCard extends StatelessWidget {
  final Fee fee;
  final VoidCallback? onTogglePaid;
  final VoidCallback? onDelete;
  const FeeCard({super.key, required this.fee, this.onTogglePaid, this.onDelete});

  @override
  Widget build(BuildContext context) {
    return Card(
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
      elevation: 4,
      child: Padding(
        padding: const EdgeInsets.all(12.0),
        child: Row(children: [
          Expanded(
            child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
              Text('\$${fee.amount.toStringAsFixed(2)}', style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 16)),
              const SizedBox(height: 6),
              Text('Due: ${fee.dueDate.toLocal().toIso8601String().split('T').first}'),
              const SizedBox(height: 4),
              Text('Status: ${fee.paid ? 'Paid' : 'Due'}', style: TextStyle(color: fee.paid ? Colors.green : Colors.red)),
            ]),
          ),
          Column(children: [
            IconButton(onPressed: onTogglePaid, icon: Icon(fee.paid ? Icons.check_circle : Icons.payment, color: fee.paid ? Colors.green : Colors.blue)),
            IconButton(onPressed: onDelete, icon: const Icon(Icons.delete, color: Colors.red))
          ])
        ]),
      ),
    );
  }
}
