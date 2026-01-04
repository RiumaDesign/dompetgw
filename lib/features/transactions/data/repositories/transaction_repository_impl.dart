import 'package:dartz/dartz.dart';
import '../../domain/entities/transaction.dart';
import '../../domain/repositories/transaction_repository.dart';
import '../data_sources/transaction_remote_data_source.dart';
import '../models/transaction_model.dart';

class TransactionRepositoryImpl implements TransactionRepository {
  final TransactionRemoteDataSource remoteDataSource;

  TransactionRepositoryImpl({required this.remoteDataSource});

  @override
  Future<Either<String, List<Transaction>>> getTransactions() async {
    try {
      final result = await remoteDataSource.getTransactions();
      return Right(result);
    } catch (e) {
      return Left(e.toString());
    }
  }

  @override
  Future<Either<String, bool>> addTransaction(Transaction data) async {
    try {
      final model = TransactionModel(
        title: data.title,
        amount: data.amount,
        isExpense: data.isExpense,
        category: data.category,
        walletId: data.walletId,
        createdAt: data.createdAt ?? DateTime.now(),
      );
      await remoteDataSource.addTransaction(model);
      return const Right(true);
    } catch (e) {
      return Left(e.toString());
    }
  }

  @override
  Future<Either<String, bool>> deleteTransaction(int id) async {
    try {
      await remoteDataSource.deleteTransaction(id);
      return const Right(true);
    } catch (e) {
      return Left(e.toString());
    }
  }

  @override
  Future<Either<String, bool>> updateTransaction(Transaction data) async {
    try {
      final model = TransactionModel(
        id: data.id, // ID Wajib ada untuk update
        title: data.title,
        amount: data.amount,
        isExpense: data.isExpense,
        category: data.category,
        walletId: data.walletId,
        createdAt: data.createdAt,
      );
      await remoteDataSource.updateTransaction(model);
      return const Right(true);
    } catch (e) {
      return Left(e.toString());
    }
  }
}
