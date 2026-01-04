import 'package:dartz/dartz.dart';
import '../entities/transaction.dart';
import '../repositories/transaction_repository.dart';

class AddTransactionUseCase {
  final TransactionRepository repository;

  AddTransactionUseCase({required this.repository});

  Future<Either<String, bool>> call(Transaction data) {
    return repository.addTransaction(data);
  }
}