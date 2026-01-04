import 'package:dartz/dartz.dart';
import '../../domain/repositories/user_repository.dart';
import '../../domain/entities/user_entity.dart';
import '../data_sources/user_remote_data_source.dart';

class UserRepositoryImpl implements UserRepository {
  final UserRemoteDataSource remoteDataSource;

  UserRepositoryImpl({required this.remoteDataSource});

  @override
  Future<Either<String, UserEntity>> getProfile() async {
    try {
      final result = await remoteDataSource.getProfile();
      return Right(result);
    } catch (e) {
      return Left(e.toString());
    }
  }

  @override
  Future<Either<String, bool>> updateProfile({required String name}) async {
    try {
      final result = await remoteDataSource.updateProfile(name: name);
      return Right(result);
    } catch (e) {
      return Left(e.toString());
    }
  }

  @override
  Future<Either<String, bool>> changePassword(String newPassword) async {
    try {
      final result = await remoteDataSource.changePassword(newPassword);
      return Right(result);
    } catch (e) {
      return Left(e.toString());
    }
  }
}
