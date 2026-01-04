import '../../domain/entities/transaction.dart';

class TransactionModel extends Transaction {
  const TransactionModel({
    super.id,
    required super.title,
    required super.amount,
    required super.isExpense,
    required super.category,
    super.walletId,
    super.createdAt,
  });

  factory TransactionModel.fromJson(Map<String, dynamic> json) {
    return TransactionModel(
      id: json['id'],
      title: json['title'],
      amount: json['amount'],
      isExpense: json['is_expense'],
      category: json['category'] ?? 'Lainnya', // Default jika null
      walletId: json['wallet_id'],
      createdAt: json['created_at'] != null
          ? DateTime.parse(json['created_at'])
          : null,
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'title': title,
      'amount': amount,
      'is_expense': isExpense,
      'category': category,
      'wallet_id': walletId,
      if (createdAt != null) 'created_at': createdAt!.toIso8601String(),
    };
  }
}
