import 'package:dartz/dartz.dart';
import '../entities/transaction.dart';

abstract class TransactionRepository {
  Future<Either<String, List<Transaction>>> getTransactions();
  Future<Either<String, bool>> addTransaction(Transaction data);
  Future<Either<String, bool>> deleteTransaction(int id);
  Future<Either<String, bool>> updateTransaction(Transaction data);
}