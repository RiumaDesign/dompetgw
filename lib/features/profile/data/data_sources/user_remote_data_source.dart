import '../models/user_model.dart';

abstract class UserRemoteDataSource {
  Future<UserModel> getProfile();
  Future<bool> updateProfile({required String name});
  Future<bool> changePassword(String newPassword);
}
