class WalletModel {
  final int? id;
  final String name;
  final String type; // Cash, Bank, E-Wallet
  final double balance; // Computed or manual

  WalletModel({
    this.id,
    required this.name,
    required this.type,
    this.balance = 0.0,
  });

  Map<String, dynamic> toMap() {
    return {
      'id': id,
      'name': name,
      'type': type,
      'balance': balance,
    };
  }

  factory WalletModel.fromMap(Map<String, dynamic> map) {
    return WalletModel(
      id: map['id'],
      name: map['name'],
      type: map['type'],
      balance: map['balance'] ?? 0.0,
    );
  }
}
