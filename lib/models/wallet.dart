class WalletModel {
  final int? id;
  final String name;
  final String type;
  final double balance; 
  final double currentBalance; 
  final String currency; 

  WalletModel({
    this.id,
    required this.name,
    required this.type,
    this.balance = 0.0,
    this.currentBalance = 0.0,
    this.currency = 'Rp',
  });

  Map<String, dynamic> toMap() {
    return {
      'id': id,
      'name': name,
      'type': type,
      'balance': balance,
      'currency': currency,
    };
  }

  factory WalletModel.fromMap(Map<String, dynamic> map, {double? computedBalance}) {
    final rawBalance = (map['balance'] as num?)?.toDouble() ?? 0.0;
    return WalletModel(
      id: map['id'] as int?,
      name: (map['name'] as String?) ?? '',
      type: (map['type'] as String?) ?? 'Cash',
      balance: rawBalance,
      currentBalance: computedBalance ?? rawBalance,
      currency: (map['currency'] as String?) ?? 'Rp',
    );
  }
}

