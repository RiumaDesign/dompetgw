part of 'transaction_bloc.dart';

abstract class TransactionState {}

class TransactionInitial extends TransactionState {}
class TransactionLoading extends TransactionState {}

class TransactionLoaded extends TransactionState {
  final List<Transaction> transactions;
  final int totalSaldo; 

  TransactionLoaded(this.transactions, this.totalSaldo);
}

class TransactionError extends TransactionState {
  final String message;
  TransactionError(this.message);
}