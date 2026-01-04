import '../models/transaction_model.dart';

abstract class TransactionRemoteDataSource {
  Future<List<TransactionModel>> getTransactions();
  Future<bool> addTransaction(TransactionModel data);
  Future<bool> deleteTransaction(int id);
  Future<bool> updateTransaction(TransactionModel data);
}