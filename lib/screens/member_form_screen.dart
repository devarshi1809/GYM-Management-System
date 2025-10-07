// ignore_for_file: use_build_context_synchronously
import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../models/member.dart';
import '../providers/member_provider.dart';

class MemberFormScreen extends StatefulWidget {
  final Member? member;
  const MemberFormScreen({super.key, this.member});

  @override
  State<MemberFormScreen> createState() => _MemberFormScreenState();
}

class _MemberFormScreenState extends State<MemberFormScreen> {
  final _formKey = GlobalKey<FormState>();
  late String name;
  late String phone;
  late String email;
  late String plan;
  late String? avatarUrl;
  late TextEditingController _avatarController;

  @override
  void initState() {
    super.initState();
  name = widget.member?.name ?? '';
  phone = widget.member?.phone ?? '';
  email = widget.member?.email ?? '';
  plan = widget.member?.plan ?? 'Monthly';
  avatarUrl = widget.member?.avatar;
  _avatarController = TextEditingController(text: avatarUrl);
  _avatarController.addListener(() {
    setState(() {
      avatarUrl = _avatarController.text;
    });
  });
  }

  @override
  void dispose() {
    _avatarController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final prov = Provider.of<MemberProvider>(context, listen: false);
    return Scaffold(
      appBar: AppBar(title: Text(widget.member == null ? 'New Member' : 'Edit Member')),
      body: Padding(
        padding: const EdgeInsets.all(16.0),
        child: Form(
          key: _formKey,
          child: ListView(
            children: [
              TextFormField(
                initialValue: name,
                decoration: const InputDecoration(labelText: 'Name'),
                validator: (v) => (v ?? '').isEmpty ? 'Required' : null,
                onSaved: (v) => name = v ?? '',
              ),
              const SizedBox(height: 8),
              TextFormField(
                controller: _avatarController,
                decoration: const InputDecoration(labelText: 'Avatar URL (optional)'),
                onSaved: (v) => avatarUrl = v,
              ),
              if (avatarUrl != null && avatarUrl!.isNotEmpty)
                Padding(
                  padding: const EdgeInsets.symmetric(vertical: 12.0),
                  child: Center(
                      child: ClipOval(
                    child: Image.network(avatarUrl!, height: 120, width: 120, fit: BoxFit.cover, errorBuilder: (_, __, ___) => Container(width: 120, height: 120, color: Colors.grey.shade200, child: Center(child: Text(name.isNotEmpty ? name[0] : '?')))),
                  )),
                ),
              TextFormField(
                initialValue: phone,
                decoration: const InputDecoration(labelText: 'Phone'),
                onSaved: (v) => phone = v ?? '',
              ),
              TextFormField(
                initialValue: email,
                decoration: const InputDecoration(labelText: 'Email'),
                onSaved: (v) => email = v ?? '',
              ),
              DropdownButtonFormField<String>(
                value: plan,
                items: const ["Monthly", "Quarterly", "Yearly"].map((e) => DropdownMenuItem(value: e, child: Text(e))).toList(),
                onChanged: (v) => setState(() => plan = v ?? 'Monthly'),
                decoration: const InputDecoration(labelText: 'Plan'),
              ),
              const SizedBox(height: 20),
              ElevatedButton(
                child: const Text('Save'),
                onPressed: () async {
                  if (!_formKey.currentState!.validate()) return;
                  _formKey.currentState!.save();
                  if (widget.member == null) {
                    await prov.addMember(Member(name: name, phone: phone, email: email, plan: plan, avatar: avatarUrl));
                  } else {
                    final m = widget.member!..name = name; m.phone = phone; m.email = email; m.plan = plan; m.avatar = avatarUrl;
                    await prov.updateMember(m);
                  }
                  if (mounted) Navigator.pop(context);
                },
              )
            ],
          ),
        ),
      ),
    );
  }
}
