// This file intentionally uses web-only APIs (dart:html). Analyzer warnings are suppressed for clarity.
// ignore_for_file: avoid_web_libraries_in_flutter, deprecated_member_use
import 'dart:convert';
import 'dart:html' as html;
import '../models/member.dart';
import '../models/fee.dart';

class DBHelperImpl {
  static final DBHelperImpl instance = DBHelperImpl._init();
  DBHelperImpl._init();

  static const _membersKey = 'gym_members';
  static const _feesKey = 'gym_fees';
  static const _attendanceKey = 'gym_attendance';

  List<Member> _loadMembersFromStorage() {
    final raw = html.window.localStorage[_membersKey];
    if (raw == null) return [];
    final List list = json.decode(raw) as List;
    return list.map((e) => Member.fromMap(Map<String, dynamic>.from(e))).toList();
  }

  void _saveMembersToStorage(List<Member> members) {
    final list = members.map((m) => m.toMap()).toList();
    html.window.localStorage[_membersKey] = json.encode(list);
  }

  List<Fee> _loadFeesFromStorage() {
    final raw = html.window.localStorage[_feesKey];
    if (raw == null) return [];
    final List list = json.decode(raw) as List;
    return list.map((e) => Fee.fromMap(Map<String, dynamic>.from(e))).toList();
  }

  void _saveAttendanceToStorage(List<Map<String, dynamic>> items) {
    html.window.localStorage[_attendanceKey] = json.encode(items);
  }

  List<Map<String, dynamic>> _loadAttendanceFromStorage() {
    final raw = html.window.localStorage[_attendanceKey];
    if (raw == null) return [];
    final List list = json.decode(raw) as List;
    return list.cast<Map<String, dynamic>>();
  }

  void _saveFeesToStorage(List<Fee> fees) {
    final list = fees.map((f) => f.toMap()).toList();
    html.window.localStorage[_feesKey] = json.encode(list);
  }

  // Member CRUD
  Future<Member> createMember(Member m) async {
    final members = _loadMembersFromStorage();
    final nextId = (members.isEmpty ? 1 : (members.map((e) => e.id ?? 0).reduce((a, b) => a > b ? a : b) + 1));
    m.id = nextId;
    members.add(m);
    _saveMembersToStorage(members);
    return m;
  }

  Future<Member?> getMember(int id) async {
    final members = _loadMembersFromStorage();
    try {
      return members.firstWhere((m) => m.id == id);
    } catch (_) {
      return null;
    }
  }

  Future<List<Member>> getAllMembers() async {
    return _loadMembersFromStorage();
  }

  Future<int> updateMember(Member m) async {
    final members = _loadMembersFromStorage();
    final idx = members.indexWhere((x) => x.id == m.id);
    if (idx == -1) return 0;
    members[idx] = m;
    _saveMembersToStorage(members);
    return 1;
  }

  Future<int> deleteMember(int id) async {
    final members = _loadMembersFromStorage();
    members.removeWhere((m) => m.id == id);
    _saveMembersToStorage(members);
    final fees = _loadFeesFromStorage();
    fees.removeWhere((f) => f.memberId == id);
    _saveFeesToStorage(fees);
    final att = _loadAttendanceFromStorage();
    att.removeWhere((a) => a['memberId'] == id);
    _saveAttendanceToStorage(att);
    return 1;
  }

  // Fee CRUD
  Future<Fee> createFee(Fee f) async {
    final fees = _loadFeesFromStorage();
    final nextId = (fees.isEmpty ? 1 : (fees.map((e) => e.id ?? 0).reduce((a, b) => a > b ? a : b) + 1));
    f.id = nextId;
    fees.add(f);
    _saveFeesToStorage(fees);
    // debug
    // ignore: avoid_print
    print('[DB WEB] createFee id=${f.id} member=${f.memberId} amount=${f.amount}');
    return f;
  }

  Future<List<Fee>> getFeesForMember(int memberId) async {
    final fees = _loadFeesFromStorage();
    // debug
    // ignore: avoid_print
    print('[DB WEB] getFeesForMember memberId=$memberId total=${fees.length}');
    return fees.where((f) => f.memberId == memberId).toList();
  }

  Future<int> updateFee(Fee f) async {
    final fees = _loadFeesFromStorage();
    final idx = fees.indexWhere((x) => x.id == f.id);
    if (idx == -1) return 0;
    fees[idx] = f;
    _saveFeesToStorage(fees);
    return 1;
  }

  Future<int> deleteFee(int id) async {
    final fees = _loadFeesFromStorage();
    fees.removeWhere((f) => f.id == id);
    _saveFeesToStorage(fees);
    return 1;
  }

  // Attendance CRUD (simple map storage)
  Future<List<Map<String, dynamic>>> getAttendanceForMember(int memberId) async {
    final list = _loadAttendanceFromStorage();
    // debug
    // ignore: avoid_print
    print('[DB WEB] getAttendanceForMember member=$memberId total=${list.length}');
    return list.where((a) => a['memberId'] == memberId).toList();
  }

  Future addAttendance(int memberId, DateTime date) async {
    final list = _loadAttendanceFromStorage();
    final nextId = list.isEmpty ? 1 : (list.map((e) => e['id'] as int).reduce((a, b) => a > b ? a : b) + 1);
    list.add({'id': nextId, 'memberId': memberId, 'date': date.toIso8601String()});
    _saveAttendanceToStorage(list);
    // debug
    // ignore: avoid_print
    print('[DB WEB] addAttendance id=$nextId member=$memberId date=${date.toIso8601String()} total=${list.length}');
  }

  Future deleteAttendance(int id) async {
    final list = _loadAttendanceFromStorage();
    list.removeWhere((a) => a['id'] == id);
    _saveAttendanceToStorage(list);
  }

  Future deleteAttendanceByIndex(int memberId, int index) async {
    final list = _loadAttendanceFromStorage();
    final filtered = list.where((a) => a['memberId'] == memberId).toList();
    if (index < 0 || index >= filtered.length) return;
    final id = filtered[index]['id'];
    list.removeWhere((a) => a['id'] == id);
    _saveAttendanceToStorage(list);
  }
}
