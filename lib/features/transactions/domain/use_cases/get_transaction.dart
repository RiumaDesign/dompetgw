import 'package:dartz/dartz.dart';
import '../entities/transaction.dart';
import '../repositories/transaction_repository.dart';

class GetTransactionUseCase {
  final TransactionRepository repository;

  GetTransactionUseCase({required this.repository});

  Future<Either<String, List<Transaction>>> call() {
    return repository.getTransactions();
  }
}