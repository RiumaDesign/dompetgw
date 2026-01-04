import 'package:dartz/dartz.dart';
import '../repositories/transaction_repository.dart';

class DeleteTransactionUseCase {
  final TransactionRepository repository;

  DeleteTransactionUseCase({required this.repository});

  Future<Either<String, bool>> call(int id) {
    return repository.deleteTransaction(id);
  }
}