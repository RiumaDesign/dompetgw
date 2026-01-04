import 'package:supabase_flutter/supabase_flutter.dart';
import 'user_remote_data_source.dart';
import '../models/user_model.dart';

class UserRemoteDataSourceImpl implements UserRemoteDataSource {
  final SupabaseClient supabase;

  UserRemoteDataSourceImpl({required this.supabase});

  @override
  Future<UserModel> getProfile() async {
    final user = supabase.auth.currentUser;
    if (user == null) {
      throw Exception('User not logged in');
    }
    return UserModel.fromSupabaseUser(user);
  }

  @override
  Future<bool> updateProfile({required String name}) async {
    try {
      final updates = UserAttributes(data: {'name': name});
      await supabase.auth.updateUser(updates);
      return true;
    } catch (e) {
      throw Exception(e.toString());
    }
  }

  @override
  Future<bool> changePassword(String newPassword) async {
    try {
      await supabase.auth.updateUser(UserAttributes(password: newPassword));
      return true;
    } catch (e) {
      throw Exception(e.toString());
    }
  }
}
