class Fee {
  int? id;
  int memberId;
  double amount;
  DateTime dueDate;
  bool paid;
  DateTime? paymentDate;

  Fee({this.id, required this.memberId, required this.amount, DateTime? dueDate, this.paid = false, this.paymentDate}) : dueDate = dueDate ?? DateTime.now();

  Map<String, dynamic> toMap() {
    return {
      'id': id,
      'memberId': memberId,
      'amount': amount,
      'dueDate': dueDate.toIso8601String(),
      'paid': paid ? 1 : 0,
      'paymentDate': paymentDate?.toIso8601String(),
    };
  }

  static Fee fromMap(Map<String, dynamic> m) => Fee(
        id: m['id'] as int?,
        memberId: m['memberId'] as int,
        amount: (m['amount'] as num).toDouble(),
        dueDate: DateTime.parse(m['dueDate'] as String),
        paid: (m['paid'] as int) == 1,
        paymentDate: m['paymentDate'] == null ? null : DateTime.parse(m['paymentDate'] as String),
      );
}
