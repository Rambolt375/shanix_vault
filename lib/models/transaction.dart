class TransactionModel {
  final String title, type;
  final int id, amount;
  final DateTime createdAt;

  TransactionModel({
    required this.id,
    required this.title,
    required this.type,
    required this.amount,
    required this.createdAt,
  });
}
