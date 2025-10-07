import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../providers/member_provider.dart';
import 'member_form_screen.dart';
import 'member_detail_screen.dart';

class MemberListScreen extends StatefulWidget {
  const MemberListScreen({super.key});

  @override
  State<MemberListScreen> createState() => _MemberListScreenState();
}

class _MemberListScreenState extends State<MemberListScreen> {
  String query = '';

  @override
  Widget build(BuildContext context) {
    final prov = Provider.of<MemberProvider>(context);
    final members = prov.members.where((m) => m.name.toLowerCase().contains(query.toLowerCase()) || m.phone.contains(query)).toList();
    return Scaffold(
      appBar: AppBar(title: const Text('Gym Members'), actions: [IconButton(onPressed: prov.loadMembers, icon: const Icon(Icons.refresh))]),
      body: Column(children: [
        Padding(
          padding: const EdgeInsets.all(12.0),
          child: TextField(
            decoration: const InputDecoration(prefixIcon: Icon(Icons.search), hintText: 'Search by name or phone', border: OutlineInputBorder()),
            onChanged: (v) => setState(() => query = v),
          ),
        ),
        Expanded(
          child: RefreshIndicator(
            onRefresh: prov.loadMembers,
            child: members.isEmpty
                ? ListView(children: const [Center(child: Padding(padding: EdgeInsets.all(24), child: Text('No members yet')))])
                : ListView.builder(
                    itemCount: members.length,
                    itemBuilder: (context, idx) {
                      final m = members[idx];
                      return Card(
                        margin: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
                        child: ListTile(
              leading: CircleAvatar(
                radius: 28,
                backgroundColor: Colors.grey.shade200,
                child: (m.avatar != null && m.avatar!.isNotEmpty)
                  ? ClipOval(child: Image.network(m.avatar!, width: 56, height: 56, fit: BoxFit.cover, errorBuilder: (_, __, ___) => Center(child: Text(m.name.isNotEmpty ? m.name[0] : '?'))))
                  : Text(m.name.isNotEmpty ? m.name[0] : '?')),
                          title: Text(m.name, style: const TextStyle(fontWeight: FontWeight.bold)),
                          subtitle: Text('${m.plan} • ${m.phone}'),
                          onTap: () => Navigator.push(context, MaterialPageRoute(builder: (_) => MemberDetailScreen(member: m))),
                          trailing: IconButton(icon: const Icon(Icons.edit), onPressed: () => Navigator.push(context, MaterialPageRoute(builder: (_) => MemberFormScreen(member: m)))),
                        ),
                      );
                    },
                  ),
          ),
        ),
      ]),
      floatingActionButton: FloatingActionButton.extended(
        icon: const Icon(Icons.person_add),
        label: const Text('New Member'),
        onPressed: () => Navigator.push(context, MaterialPageRoute(builder: (_) => const MemberFormScreen())),
      ),
    );
  }
}
