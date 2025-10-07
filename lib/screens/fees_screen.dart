import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../providers/member_provider.dart';

class FeesScreen extends StatelessWidget {
  const FeesScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final prov = Provider.of<MemberProvider>(context);
    return FutureBuilder<List<Map<String, dynamic>>>(
      future: prov.getAllFees(),
      builder: (context, snap) {
        if (snap.connectionState != ConnectionState.done) return const Center(child: CircularProgressIndicator());
        final list = snap.data ?? [];
        if (list.isEmpty) return const Center(child: Padding(padding: EdgeInsets.all(24), child: Text('No fees recorded')));
        return RefreshIndicator(
          onRefresh: prov.loadMembers,
          child: ListView.separated(
            padding: const EdgeInsets.all(12),
            separatorBuilder: (_, __) => const Divider(),
            itemCount: list.length,
            itemBuilder: (context, i) {
              final m = list[i]['member'] as dynamic;
              final f = list[i]['fee'] as dynamic;
              final isPaid = (f as dynamic).paid as bool;
              return ListTile(
                leading: CircleAvatar(backgroundColor: Colors.grey.shade200, child: (m.avatar != null && m.avatar!.isNotEmpty) ? Image.network(m.avatar!, width: 40, height: 40, fit: BoxFit.cover, errorBuilder: (_, __, ___) => Text(m.name.isNotEmpty ? m.name[0] : '?')) : Text(m.name.isNotEmpty ? m.name[0] : '?')),
                title: Text(m.name),
                subtitle: Text('Due: ${(f as dynamic).dueDate.toLocal().toIso8601String().split('T').first}'),
                trailing: Chip(label: Text(isPaid ? 'Paid' : 'Due'), backgroundColor: isPaid ? Colors.green.shade100 : Colors.red.shade100),
              );
            },
          ),
        );
      },
    );
  }
}
