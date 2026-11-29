class DebtModel {
  final int? id;
  final String personName;
  final double amount;
  final double paidAmount;
  final String type; // 'Hutang' or 'Piutang'
  final DateTime date;
  final DateTime? dueDate;
  final bool isPaid;
  final String notes;
  final String phoneNumber;

  DebtModel({
    this.id,
    required this.personName,
    required this.amount,
    this.paidAmount = 0.0,
    required this.type,
    required this.date,
    this.dueDate,
    this.isPaid = false,
    this.notes = '',
    this.phoneNumber = '',
  });

  double get remainingAmount => (amount - paidAmount).clamp(0.0, double.infinity);

  Map<String, dynamic> toMap() {
    return {
      'id': id,
      'person_name': personName,
      'amount': amount,
      'paid_amount': paidAmount,
      'type': type,
      'date': date.toIso8601String(),
      'due_date': dueDate?.toIso8601String(),
      'is_paid': isPaid ? 1 : 0,
      'notes': notes,
      'phone_number': phoneNumber,
    };
  }

  factory DebtModel.fromMap(Map<String, dynamic> map) {
    return DebtModel(
      id: map['id'] as int?,
      personName: (map['person_name'] as String?) ?? '',
      amount: (map['amount'] as num?)?.toDouble() ?? 0.0,
      paidAmount: (map['paid_amount'] as num?)?.toDouble() ?? 0.0,
      type: (map['type'] as String?) ?? 'Piutang',
      date: DateTime.parse(map['date'] as String),
      dueDate: map['due_date'] != null ? DateTime.tryParse(map['due_date'] as String) : null,
      isPaid: (map['is_paid'] as int?) == 1,
      notes: (map['notes'] as String?) ?? '',
      phoneNumber: (map['phone_number'] as String?) ?? '',
    );
  }

  DebtModel copyWith({
    int? id,
    String? personName,
    double? amount,
    double? paidAmount,
    String? type,
    DateTime? date,
    DateTime? dueDate,
    bool? isPaid,
    String? notes,
    String? phoneNumber,
  }) {
    return DebtModel(
      id: id ?? this.id,
      personName: personName ?? this.personName,
      amount: amount ?? this.amount,
      paidAmount: paidAmount ?? this.paidAmount,
      type: type ?? this.type,
      date: date ?? this.date,
      dueDate: dueDate ?? this.dueDate,
      isPaid: isPaid ?? this.isPaid,
      notes: notes ?? this.notes,
      phoneNumber: phoneNumber ?? this.phoneNumber,
    );
  }
}
