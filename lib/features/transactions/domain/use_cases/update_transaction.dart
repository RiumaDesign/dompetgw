import 'package:dartz/dartz.dart';
import '../entities/transaction.dart';
import '../repositories/transaction_repository.dart';

class UpdateTransactionUseCase {
  final TransactionRepository repository;

  UpdateTransactionUseCase({required this.repository});

  Future<Either<String, bool>> call(Transaction data) {
    return repository.updateTransaction(data);
  }
}