// ignore_for_file: use_build_context_synchronously, curly_braces_in_flow_control_structures
import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../models/member.dart';
import '../models/fee.dart';
import '../providers/member_provider.dart';

class MemberDetailScreen extends StatefulWidget {
  final Member member;
  const MemberDetailScreen({super.key, required this.member});

  @override
  State<MemberDetailScreen> createState() => _MemberDetailScreenState();
}

class _MemberDetailScreenState extends State<MemberDetailScreen> with TickerProviderStateMixin {
  late Future<List<Fee>> _fees;
  late Future<List<Map<String, dynamic>>> _attendance;
  late TabController _tabController;

  @override
  void initState() {
    super.initState();
    _tabController = TabController(length: 3, vsync: this);
    _loadData();
  }

  void _loadData() {
    _fees = Provider.of<MemberProvider>(context, listen: false).feesForMember(widget.member.id!);
    _attendance = Provider.of<MemberProvider>(context, listen: false).attendanceForMember(widget.member.id!);
  }

  Future _addFeeDialog() async {
    final formKey = GlobalKey<FormState>();
    double amount = 0;
    DateTime due = DateTime.now();
    final prov = Provider.of<MemberProvider>(context, listen: false);
    await showDialog(
      context: context,
      builder: (_) => AlertDialog(
        title: const Text('Add Fee'),
        content: Form(
          key: formKey,
          child: Column(mainAxisSize: MainAxisSize.min, children: [
            TextFormField(
              decoration: const InputDecoration(labelText: 'Amount'),
              keyboardType: const TextInputType.numberWithOptions(decimal: true),
              validator: (v) => (v ?? '').isEmpty ? 'Enter amount' : null,
              onSaved: (v) => amount = double.tryParse(v ?? '0') ?? 0,
            ),
            const SizedBox(height: 8),
            Row(children: [
              Text('Due: ${due.toLocal().toIso8601String().split('T').first}'),
              const Spacer(),
              TextButton(
                  onPressed: () async {
                    final picked = await showDatePicker(context: context, initialDate: due, firstDate: DateTime(2000), lastDate: DateTime(2100));
                    if (picked != null) setState(() => due = picked);
                  },
                  child: const Text('Pick Date'))
            ])
          ]),
        ),
        actions: [
          TextButton(onPressed: () => Navigator.pop(context), child: const Text('Cancel')),
          ElevatedButton(
              onPressed: () async {
                if (!formKey.currentState!.validate()) return;
                formKey.currentState!.save();
                  await prov.addFee(Fee(memberId: widget.member.id!, amount: amount, dueDate: due));
                  _loadData();
                  if (mounted) {
                    setState(() {});
                    Navigator.pop(context);
                    ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text('Fee of \$${amount.toStringAsFixed(2)} added.')));
                  }
              },
              child: const Text('Add'))
        ],
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final prov = Provider.of<MemberProvider>(context);
    return Scaffold(
      appBar: AppBar(
        title: Row(children: [
      CircleAvatar(
        radius: 18,
        backgroundColor: Colors.grey.shade200,
        child: (widget.member.avatar != null && widget.member.avatar!.isNotEmpty)
          ? ClipOval(child: Image.network(widget.member.avatar!, width: 36, height: 36, fit: BoxFit.cover, errorBuilder: (_, __, ___) => Center(child: Text(widget.member.name.isNotEmpty ? widget.member.name[0] : '?'))))
          : Text(widget.member.name.isNotEmpty ? widget.member.name[0] : '?')),
          const SizedBox(width: 12),
          Text(widget.member.name)
        ]),
        bottom: TabBar(controller: _tabController, tabs: const [Tab(text: 'Details'), Tab(text: 'Fees'), Tab(text: 'Attendance')]),
        actions: [
          IconButton(
              onPressed: () async {
                await prov.deleteMember(widget.member.id!);
                if (mounted) Navigator.pop(context);
              },
              icon: const Icon(Icons.delete))
        ],
      ),
      body: TabBarView(controller: _tabController, children: [
        // Details
        Padding(
          padding: const EdgeInsets.all(16),
          child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
            Text('Phone: ${widget.member.phone}', style: const TextStyle(fontSize: 16)),
            Text('Email: ${widget.member.email}', style: const TextStyle(fontSize: 16)),
            Text('Plan: ${widget.member.plan}', style: const TextStyle(fontSize: 16)),
            const SizedBox(height: 12),
            Text('Joined: ${widget.member.joinDate.toLocal().toIso8601String().split('T').first}')
          ]),
        ),

        // Fees
        Padding(
          padding: const EdgeInsets.all(8),
          child: Column(children: [
            Row(mainAxisAlignment: MainAxisAlignment.spaceBetween, children: [
              const Text('Fees', style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold)),
              ElevatedButton.icon(onPressed: _addFeeDialog, icon: const Icon(Icons.add), label: const Text('Add Fee'))
            ]),
            const SizedBox(height: 8),
            Expanded(
                child: FutureBuilder<List<Fee>>(
              future: _fees,
              builder: (context, snap) {
                if (snap.connectionState != ConnectionState.done) return const Center(child: CircularProgressIndicator());
                final fees = snap.data ?? [];
                if (fees.isEmpty) return const Center(child: Text('No fees'));
                return ListView.separated(
                  separatorBuilder: (_, __) => const Divider(),
                  itemCount: fees.length,
                  itemBuilder: (context, i) {
                    final f = fees[i];
                    return Card(
                      margin: const EdgeInsets.symmetric(vertical: 6, horizontal: 4),
                      child: Padding(
                        padding: const EdgeInsets.all(12.0),
                        child: Row(children: [
                          Expanded(
                            child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
                              Text('\$${f.amount.toStringAsFixed(2)}', style: const TextStyle(fontWeight: FontWeight.w700, fontSize: 16)),
                              const SizedBox(height: 6),
                              Text('Due: ${f.dueDate.toLocal().toIso8601String().split('T').first}'),
                              const SizedBox(height: 4),
                              Text(
                                'Status: ${f.paid ? 'Paid' : 'Unpaid'}${f.paymentDate != null ? ' on ${f.paymentDate!.toLocal().toIso8601String().split('T').first}' : ''}',
                                style: TextStyle(color: f.paid ? Colors.green : Colors.orange),
                              ),
                            ]),
                          ),
                          Column(children: [
                            IconButton(
                                onPressed: () async {
                                  f.paid = !f.paid;
                                  if (f.paid) f.paymentDate = DateTime.now(); else f.paymentDate = null;
                                  await prov.updateFee(f);
                                  _loadData();
                                  if (mounted) {
                                    setState(() {});
                                    ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text(f.paid ? 'Marked as paid' : 'Marked as unpaid')));
                                  }
                                },
                                icon: Icon(f.paid ? Icons.check_circle : Icons.payment, color: f.paid ? Colors.green : Colors.blue)),
                            IconButton(
                                onPressed: () async {
                                  final ok = await showDialog<bool>(context: context, builder: (ctx) => AlertDialog(title: const Text('Delete fee?'), content: const Text('Are you sure you want to delete this fee?'), actions: [TextButton(onPressed: () => Navigator.pop(ctx, false), child: Text('Cancel')), TextButton(onPressed: () => Navigator.pop(ctx, true), child: Text('Delete'))]));
                                  if (ok == true) {
                                    await prov.deleteFee(f.id!);
                                    _loadData();
                                    setState(() {});
                                  }
                                },
                                icon: const Icon(Icons.delete, color: Colors.red))
                          ])
                        ]),
                      ),
                    );
                  },
                );
              },
            ))
          ]),
        ),

        // Attendance
        Padding(
          padding: const EdgeInsets.all(12),
          child: Column(children: [
            Row(mainAxisAlignment: MainAxisAlignment.spaceBetween, children: [
              const Text('Attendance', style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold)),
              ElevatedButton.icon(
                  onPressed: () async {
                    await prov.addAttendance(widget.member.id!, DateTime.now());
                    _loadData();
                    setState(() {});
                  },
                  icon: const Icon(Icons.fingerprint),
                  label: const Text('Mark Present'))
            ]),
            const SizedBox(height: 8),
            Expanded(
                child: FutureBuilder<List<Map<String, dynamic>>>(
              future: _attendance,
              builder: (context, snap) {
                if (snap.connectionState != ConnectionState.done) return const Center(child: CircularProgressIndicator());
                final att = snap.data ?? [];
                if (att.isEmpty) return const Center(child: Text('No attendance recorded'));
                return ListView.separated(
                    separatorBuilder: (_, __) => const Divider(),
                    itemCount: att.length,
                    itemBuilder: (context, i) {
                      final a = att[i];
                      final date = DateTime.parse(a['date']).toLocal();
                      return ListTile(
                        title: Text(date.toIso8601String().split('T').first),
                        subtitle: Text('${date.hour.toString().padLeft(2, '0')}:${date.minute.toString().padLeft(2, '0')}'),
                        trailing: IconButton(
                          onPressed: () async {
                            final ok = await showDialog<bool>(
                              context: context,
                              builder: (ctx) => AlertDialog(
                                title: const Text('Delete attendance?'),
                                content: const Text('Remove this attendance record?'),
                                actions: [
                                  TextButton(onPressed: () => Navigator.pop(ctx, false), child: const Text('Cancel')),
                                  TextButton(onPressed: () => Navigator.pop(ctx, true), child: const Text('Delete'))
                                ],
                              ),
                            );
                            if (ok == true) {
                              await prov.deleteAttendanceForMemberAtIndex(widget.member.id!, i);
                              _loadData();
                              if (mounted) setState(() {});
                            }
                          },
                          icon: const Icon(Icons.delete, color: Colors.red),
                        ),
                      );
                    });
              },
            ))
          ]),
        )
      ]),
    );
  }
}
