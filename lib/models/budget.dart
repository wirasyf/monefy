class BudgetModel {
  final int? id;
  final String category;
  final double amount;
  final String period; // 'monthly'

  BudgetModel({
    this.id,
    required this.category,
    required this.amount,
    this.period = 'monthly',
  });

  Map<String, dynamic> toMap() {
    return {
      'id': id,
      'category': category,
      'amount': amount,
      'period': period,
    };
  }

  factory BudgetModel.fromMap(Map<String, dynamic> map) {
    return BudgetModel(
      id: map['id'] as int?,
      category: map['category'] as String,
      amount: (map['amount'] as num?)?.toDouble() ?? 0.0,
      period: (map['period'] as String?) ?? 'monthly',
    );
  }

  BudgetModel copyWith({
    int? id,
    String? category,
    double? amount,
    String? period,
  }) {
    return BudgetModel(
      id: id ?? this.id,
      category: category ?? this.category,
      amount: amount ?? this.amount,
      period: period ?? this.period,
    );
  }
}
