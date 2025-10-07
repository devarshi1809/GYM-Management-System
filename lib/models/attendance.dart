class Attendance {
  int? id;
  int memberId;
  DateTime date;

  Attendance({this.id, required this.memberId, DateTime? date}) : date = date ?? DateTime.now();

  Map<String, dynamic> toMap() => {
        'id': id,
        'memberId': memberId,
        'date': date.toIso8601String(),
      };

  static Attendance fromMap(Map<String, dynamic> m) => Attendance(
        id: m['id'] as int?,
        memberId: m['memberId'] as int,
        date: DateTime.parse(m['date'] as String),
      );
}
