import 'package:flutter/material.dart';
import '../models/member.dart';

class MemberTile extends StatelessWidget {
  final Member member;
  final VoidCallback? onTap;
  const MemberTile({super.key, required this.member, this.onTap});

  @override
  Widget build(BuildContext context) {
    return ListTile(
      onTap: onTap,
      leading: CircleAvatar(radius: 26, backgroundImage: member.avatar != null && member.avatar!.isNotEmpty ? NetworkImage(member.avatar!) : null, child: member.avatar == null || member.avatar!.isEmpty ? Text(member.name.isNotEmpty ? member.name[0] : '?') : null),
      title: Text(member.name, style: const TextStyle(fontWeight: FontWeight.bold)),
  subtitle: Text('${member.plan} • ${member.phone}'),
      trailing: const Icon(Icons.chevron_right),
    );
  }
}
