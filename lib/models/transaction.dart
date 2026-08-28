class TransactionModel {
  final int? id;
  final DateTime date;
  final String type; // 'Income' or 'Expense'
  final String category;
  final double amount;
  final String notes;
  final int? walletId;

  TransactionModel({
    this.id,
    required this.date,
    required this.type,
    required this.category,
    required this.amount,
    required this.notes,
    this.walletId,
  });

  Map<String, dynamic> toMap() {
    return {
      'id': id,
      'date': date.toIso8601String(),
      'type': type,
      'category': category,
      'amount': amount,
      'notes': notes,
      'wallet_id': walletId,
    };
  }

  factory TransactionModel.fromMap(Map<String, dynamic> map) {
    return TransactionModel(
      id: map['id'],
      date: DateTime.parse(map['date']),
      type: map['type'],
      category: map['category'],
      amount: map['amount'],
      notes: map['notes'],
      walletId: map['wallet_id'],
    );
  }
}
