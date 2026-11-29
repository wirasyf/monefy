class RecurringModel {
  final int? id;
  final String title;
  final double amount;
  final String type; // 'Expense' or 'Income'
  final String category;
  final int? walletId;
  final String frequency; // 'monthly', 'weekly', 'yearly'
  final int dueDay;
  final DateTime nextDueDate;
  final bool isActive;
  final String notes;

  RecurringModel({
    this.id,
    required this.title,
    required this.amount,
    required this.type,
    required this.category,
    this.walletId,
    this.frequency = 'monthly',
    this.dueDay = 1,
    required this.nextDueDate,
    this.isActive = true,
    this.notes = '',
  });

  Map<String, dynamic> toMap() {
    return {
      'id': id,
      'title': title,
      'amount': amount,
      'type': type,
      'category': category,
      'wallet_id': walletId ?? 1,
      'frequency': frequency,
      'due_day': dueDay,
      'next_due_date': nextDueDate.toIso8601String(),
      'is_active': isActive ? 1 : 0,
      'notes': notes,
    };
  }

  factory RecurringModel.fromMap(Map<String, dynamic> map) {
    return RecurringModel(
      id: map['id'] as int?,
      title: (map['title'] as String?) ?? '',
      amount: (map['amount'] as num?)?.toDouble() ?? 0.0,
      type: (map['type'] as String?) ?? 'Expense',
      category: (map['category'] as String?) ?? 'Bills',
      walletId: (map['wallet_id'] as int?) ?? 1,
      frequency: (map['frequency'] as String?) ?? 'monthly',
      dueDay: (map['due_day'] as int?) ?? 1,
      nextDueDate: DateTime.parse(map['next_due_date'] as String),
      isActive: (map['is_active'] as int?) == 1,
      notes: (map['notes'] as String?) ?? '',
    );
  }

  RecurringModel copyWith({
    int? id,
    String? title,
    double? amount,
    String? type,
    String? category,
    int? walletId,
    String? frequency,
    int? dueDay,
    DateTime? nextDueDate,
    bool? isActive,
    String? notes,
  }) {
    return RecurringModel(
      id: id ?? this.id,
      title: title ?? this.title,
      amount: amount ?? this.amount,
      type: type ?? this.type,
      category: category ?? this.category,
      walletId: walletId ?? this.walletId,
      frequency: frequency ?? this.frequency,
      dueDay: dueDay ?? this.dueDay,
      nextDueDate: nextDueDate ?? this.nextDueDate,
      isActive: isActive ?? this.isActive,
      notes: notes ?? this.notes,
    );
  }
}
