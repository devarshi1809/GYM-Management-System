import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../providers/member_provider.dart';

class AttendanceScreen extends StatelessWidget {
  const AttendanceScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final prov = Provider.of<MemberProvider>(context);
    return FutureBuilder(
      future: Future.wait(prov.members.map((m) => prov.attendanceForMember(m.id!)).toList()),
      builder: (context, snap) {
        if (snap.connectionState != ConnectionState.done) {
          return const Center(child: CircularProgressIndicator());
        }
        final data = snap.data ?? [];
        final lists = List<List<Map<String, dynamic>>>.from(data);
        final all = <Map<String, dynamic>>[];
        for (var l in lists) {
          all.addAll(l);
        }
        all.sort((a, b) => b['date'].compareTo(a['date']));
        if (all.isEmpty) return const Center(child: Text('No attendance recorded'));
        return ListView.separated(
          padding: const EdgeInsets.all(12),
          separatorBuilder: (_, __) => const Divider(),
          itemCount: all.length,
          itemBuilder: (context, i) {
            final a = all[i];
            final dt = DateTime.parse(a['date']).toLocal();
            return ListTile(
              title: Text(dt.toIso8601String().split('T').first),
              subtitle: Text('${dt.hour.toString().padLeft(2, '0')}:${dt.minute.toString().padLeft(2, '0')}'),
            );
          },
        );
      },
    );
  }
}
