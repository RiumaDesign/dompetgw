part of 'transaction_bloc.dart';

abstract class TransactionEvent {}

class GetTransactionEvent extends TransactionEvent {}

class AddTransactionEvent extends TransactionEvent {
  final Transaction transaction;
  AddTransactionEvent(this.transaction);
}

class DeleteTransactionEvent extends TransactionEvent {
  final int id;
  DeleteTransactionEvent(this.id);
}
class UpdateTransactionEvent extends TransactionEvent {
  final Transaction transaction;
  UpdateTransactionEvent(this.transaction);
}