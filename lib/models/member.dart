class Member {
  int? id;
  String name;
  String phone;
  String email;
  String plan;
  DateTime joinDate;
  String? avatar;

  Member({this.id, required this.name, required this.phone, required this.email, required this.plan, DateTime? joinDate, this.avatar}) : joinDate = joinDate ?? DateTime.now();

  Map<String, dynamic> toMap() {
    return {
      'id': id,
      'name': name,
      'phone': phone,
      'email': email,
      'plan': plan,
      'joinDate': joinDate.toIso8601String(),
      'avatar': avatar,
    };
  }

  static Member fromMap(Map<String, dynamic> m) => Member(
        id: m['id'] as int?,
        name: m['name'] as String? ?? '',
        phone: m['phone'] as String? ?? '',
        email: m['email'] as String? ?? '',
        plan: m['plan'] as String? ?? '',
        joinDate: DateTime.parse(m['joinDate'] as String),
        avatar: m['avatar'] as String?,
      );
}
