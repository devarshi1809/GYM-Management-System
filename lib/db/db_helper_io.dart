import 'package:sqflite/sqflite.dart';
import 'package:path/path.dart';
import 'package:path_provider/path_provider.dart';
import '../models/member.dart';
import '../models/fee.dart';

class DBHelperImpl {
  static final DBHelperImpl instance = DBHelperImpl._init();
  static Database? _database;
  DBHelperImpl._init();

  Future<Database> get database async {
    if (_database != null) return _database!;
    _database = await _initDB('gym.db');
    return _database!;
  }

  Future<Database> _initDB(String fileName) async {
    final docsDir = await getApplicationDocumentsDirectory();
    final path = join(docsDir.path, fileName);
    return await openDatabase(path, version: 1, onCreate: _createDB);
  }

  Future _createDB(Database db, int version) async {
    await db.execute('''
    CREATE TABLE members(
      id INTEGER PRIMARY KEY AUTOINCREMENT,
      name TEXT NOT NULL,
      phone TEXT,
      email TEXT,
      plan TEXT,
      joinDate TEXT,
      avatar TEXT
    )
    ''');

    await db.execute('''
    CREATE TABLE fees(
      id INTEGER PRIMARY KEY AUTOINCREMENT,
      memberId INTEGER NOT NULL,
      amount REAL NOT NULL,
      dueDate TEXT,
      paid INTEGER DEFAULT 0,
      paymentDate TEXT,
      FOREIGN KEY(memberId) REFERENCES members(id) ON DELETE CASCADE
    )
    ''');
    await db.execute('''
    CREATE TABLE attendance(
      id INTEGER PRIMARY KEY AUTOINCREMENT,
      memberId INTEGER NOT NULL,
      date TEXT,
      FOREIGN KEY(memberId) REFERENCES members(id) ON DELETE CASCADE
    )
    ''');
  }

  // Member CRUD
  Future<Member> createMember(Member m) async {
    final db = await instance.database;
    final id = await db.insert('members', m.toMap());
    m.id = id;
    return m;
  }

  Future<Member?> getMember(int id) async {
    final db = await instance.database;
    final maps = await db.query('members', where: 'id=?', whereArgs: [id]);
    if (maps.isNotEmpty) return Member.fromMap(maps.first);
    return null;
  }

  Future<List<Member>> getAllMembers() async {
    final db = await instance.database;
    final rows = await db.query('members', orderBy: 'name');
    return rows.map((r) => Member.fromMap(r)).toList();
  }

  Future<int> updateMember(Member m) async {
    final db = await instance.database;
    return await db.update('members', m.toMap(), where: 'id=?', whereArgs: [m.id]);
  }

  Future<int> deleteMember(int id) async {
    final db = await instance.database;
    return await db.delete('members', where: 'id=?', whereArgs: [id]);
  }

  // Fee CRUD
  Future<Fee> createFee(Fee f) async {
    final db = await instance.database;
    final id = await db.insert('fees', f.toMap());
    f.id = id;
    // debug
    // ignore: avoid_print
    print('[DB IO] createFee id=${f.id} member=${f.memberId} amount=${f.amount}');
    return f;
  }

  Future<List<Fee>> getFeesForMember(int memberId) async {
    final db = await instance.database;
    final rows = await db.query('fees', where: 'memberId=?', whereArgs: [memberId], orderBy: 'dueDate DESC');
    // debug
    // ignore: avoid_print
    print('[DB IO] getFeesForMember memberId=$memberId total=${rows.length}');
    return rows.map((r) => Fee.fromMap(r)).toList();
  }

  Future<int> updateFee(Fee f) async {
    final db = await instance.database;
    return await db.update('fees', f.toMap(), where: 'id=?', whereArgs: [f.id]);
  }

  Future<int> deleteFee(int id) async {
    final db = await instance.database;
    return await db.delete('fees', where: 'id=?', whereArgs: [id]);
  }

  // Attendance CRUD
  Future<int> addAttendance(int memberId, DateTime date) async {
    final db = await instance.database;
    final id = await db.insert('attendance', {'memberId': memberId, 'date': date.toIso8601String()});
    // debug
    // ignore: avoid_print
    print('[DB IO] addAttendance id=$id member=$memberId date=${date.toIso8601String()}');
    return id;
  }

  Future<List<Map<String, dynamic>>> getAttendanceForMember(int memberId) async {
    final db = await instance.database;
    final rows = await db.query('attendance', where: 'memberId=?', whereArgs: [memberId], orderBy: 'date DESC');
    // debug
    // ignore: avoid_print
    print('[DB IO] getAttendanceForMember member=$memberId total=${rows.length}');
    return rows;
  }

  Future<int> deleteAttendance(int id) async {
    final db = await instance.database;
    return await db.delete('attendance', where: 'id=?', whereArgs: [id]);
  }

  Future close() async {
    final db = await instance.database;
    db.close();
  }
}
