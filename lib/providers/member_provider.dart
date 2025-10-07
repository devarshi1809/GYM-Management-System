import 'package:flutter/material.dart';
import '../db/db_helper.dart';
import '../models/member.dart';
import '../models/fee.dart';
// ...existing code... (attendance model only used as map entries in web fallback)

class MemberProvider extends ChangeNotifier {
  final db = DBHelperImpl.instance;
  List<Member> members = [];

  Future loadMembers() async {
    members = await db.getAllMembers();
    // debug
    // ignore: avoid_print
    print('[MemberProvider] loaded ${members.length} members');
    notifyListeners();
  }

  Future addMember(Member m) async {
    await db.createMember(m);
    await loadMembers();
    // ignore: avoid_print
    print('[MemberProvider] added member ${m.name}');
  }

  Future updateMember(Member m) async {
    await db.updateMember(m);
    await loadMembers();
    // ignore: avoid_print
    print('[MemberProvider] updated member ${m.id}');
  }

  Future deleteMember(int id) async {
    await db.deleteMember(id);
    await loadMembers();
    // ignore: avoid_print
    print('[MemberProvider] deleted member $id');
  }

  Future<List<Fee>> feesForMember(int memberId) async {
    return await db.getFeesForMember(memberId);
  }

  Future addFee(Fee f) async {
    await db.createFee(f);
    notifyListeners();
    // ignore: avoid_print
    print('[MemberProvider] added fee for member ${f.memberId} amount=${f.amount}');
  }

  Future updateFee(Fee f) async {
    await db.updateFee(f);
    notifyListeners();
    // ignore: avoid_print
    print('[MemberProvider] updated fee ${f.id}');
  }

  Future deleteFee(int id) async {
    await db.deleteFee(id);
    notifyListeners();
    // ignore: avoid_print
    print('[MemberProvider] deleted fee $id');
  }

  Future<List<Map<String, dynamic>>> attendanceForMember(int memberId) async {
    if ((db as dynamic).getAttendanceForMember != null) {
      return await (db as dynamic).getAttendanceForMember(memberId);
    }
    return [];
  }

  Future addAttendance(int memberId, DateTime date) async {
    if ((db as dynamic).addAttendance != null) {
      await (db as dynamic).addAttendance(memberId, date);
      notifyListeners();
    }
  }

  Future deleteAttendanceForMemberAtIndex(int memberId, int index) async {
    // web stores attendance as list of maps; io will have attendance table with ids
    if ((db as dynamic).getAttendanceForMember != null) {
      final list = await (db as dynamic).getAttendanceForMember(memberId);
      if (list.isEmpty) return;
      final item = list[index];
      if (item == null) return;
      final id = item['id'];
      if (id != null && (db as dynamic).deleteAttendance != null) {
        await (db as dynamic).deleteAttendance(id);
        notifyListeners();
      } else {
        // fallback: web-style remove by index: re-save filtered list
        if ((db as dynamic).deleteAttendanceByIndex != null) {
          await (db as dynamic).deleteAttendanceByIndex(memberId, index);
          notifyListeners();
        }
      }
    }
  }

  Future<List<Map<String, dynamic>>> getAllFees() async {
    final out = <Map<String, dynamic>>[];
    for (final m in members) {
      final fees = await feesForMember(m.id!);
      for (final f in fees) {
        out.add({'member': m, 'fee': f});
      }
    }
    return out;
  }

  // Debug helper: create a sample member, fee and attendance to verify flows
  Future seedSampleData() async {
    final m = Member(name: 'Sample User', phone: '123456', email: 'sample@example.com', plan: 'Monthly');
    final created = await db.createMember(m);
    // add fee
    final f = Fee(memberId: created.id!, amount: 49.99);
    await db.createFee(f);
    // add attendance
    if ((db as dynamic).addAttendance != null) await (db as dynamic).addAttendance(created.id!, DateTime.now());
    await loadMembers();
    // debug
    // ignore: avoid_print
    print('[MemberProvider] seeded sample member id=${created.id}');
    // Dump DB contents for debugging (members, fees, attendance)
    try {
      final allMembers = await db.getAllMembers();
      final dump = <String, dynamic>{};
      dump['members'] = allMembers.map((m) => m.toMap()).toList();
      final feesOut = <Map<String, dynamic>>[];
      final attendanceOut = <Map<String, dynamic>>[];
      for (final mem in allMembers) {
        final memberFees = await feesForMember(mem.id!);
        for (final fee in memberFees) {
          feesOut.add(fee.toMap());
        }
        if ((db as dynamic).getAttendanceForMember != null) {
          final att = await (db as dynamic).getAttendanceForMember(mem.id!);
          for (final a in att) {
            attendanceOut.add(Map<String, dynamic>.from(a));
          }
        }
      }
      dump['fees'] = feesOut;
      dump['attendance'] = attendanceOut;
      // ignore: avoid_print
      print('[MemberProvider] DB DUMP: ${dump}');
    } catch (e) {
      // ignore: avoid_print
      print('[MemberProvider] dump error: $e');
    }
  }
}
