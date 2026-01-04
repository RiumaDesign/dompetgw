import 'package:supabase_flutter/supabase_flutter.dart';
import 'transaction_remote_data_source.dart';
import '../models/transaction_model.dart';

class TransactionRemoteDataSourceImpl implements TransactionRemoteDataSource {
  final SupabaseClient supabase;

  TransactionRemoteDataSourceImpl({required this.supabase});

  @override
  Future<List<TransactionModel>> getTransactions() async {
    final user = supabase.auth.currentUser;
    if (user == null) return [];

    final response = await supabase
        .from('transactions')
        .select()
        .eq('user_id', user.id) // Filter by user_id
        .order('created_at', ascending: false);
    return (response as List).map((e) => TransactionModel.fromJson(e)).toList();
  }

  @override
  Future<bool> addTransaction(TransactionModel data) async {
    final user = supabase.auth.currentUser;
    if (user == null) throw Exception("User not logged in");

    final dataMap = data.toJson();
    dataMap['user_id'] = user.id; // Add user_id

    await supabase.from('transactions').insert(dataMap);
    return true;
  }

  @override
  Future<bool> deleteTransaction(int id) async {
    final user = supabase.auth.currentUser;
    if (user == null) return false;

    await supabase
        .from('transactions')
        .delete()
        .eq('id', id)
        .eq('user_id', user.id);
    return true;
  }

  @override
  Future<bool> updateTransaction(TransactionModel data) async {
    final user = supabase.auth.currentUser;
    if (user == null) return false;

    // Update data di Supabase berdasarkan ID dan User ID
    await supabase
        .from('transactions')
        .update(data.toJson())
        .eq('id', data.id!)
        .eq('user_id', user.id);
    return true;
  }
}
