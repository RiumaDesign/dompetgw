import 'package:supabase_flutter/supabase_flutter.dart';
import 'wallet_remote_data_source.dart';
import '../models/wallet_model.dart';

class WalletRemoteDataSourceImpl implements WalletRemoteDataSource {
  final SupabaseClient supabase;

  WalletRemoteDataSourceImpl({required this.supabase});

  @override
  Future<List<WalletModel>> getWallets() async {
    final user = supabase.auth.currentUser;
    if (user == null) return [];

    final response = await supabase
        .from('wallets')
        .select()
        .eq('user_id', user.id) // Filter by user_id
        .order('created_at');
    return (response as List).map((e) => WalletModel.fromJson(e)).toList();
  }

  @override
  Future<bool> addWallet(WalletModel wallet) async {
    final user = supabase.auth.currentUser;
    if (user == null) throw Exception("User not logged in");

    final dataMap = wallet.toJson();
    dataMap['user_id'] = user.id; // Add user_id
    await supabase.from('wallets').insert(dataMap);
    return true;
  }
}
