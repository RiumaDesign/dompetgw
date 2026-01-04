import 'package:dartz/dartz.dart';
import '../entities/user_entity.dart';

abstract class UserRepository {
  Future<Either<String, UserEntity>> getProfile();
  Future<Either<String, bool>> updateProfile({required String name});
  Future<Either<String, bool>> changePassword(String newPassword);
}
