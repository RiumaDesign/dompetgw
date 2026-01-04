import 'package:equatable/equatable.dart';

class Transaction extends Equatable {
  final int? id;
  final String title;
  final int amount;
  final bool isExpense;
  final String category; // <--- Tambahan baru
  final int? walletId; // <--- Tambahan baru (nullable sementara untuk transisi)
  final DateTime? createdAt;

  const Transaction({
    this.id,
    required this.title,
    required this.amount,
    required this.isExpense,
    required this.category, // <--- Tambahan baru
    this.walletId, // <--- Tambahan baru
    this.createdAt,
  });

  @override
  List<Object?> get props => [
    id,
    title,
    amount,
    isExpense,
    category,
    walletId,
    createdAt,
  ];
}
