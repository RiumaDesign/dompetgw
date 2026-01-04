import 'package:dartz/dartz.dart';
import '../repositories/user_repository.dart';

class ChangePasswordUseCase {
  final UserRepository repository;

  ChangePasswordUseCase({required this.repository});

  Future<Either<String, bool>> call(String newPassword) {
    return repository.changePassword(newPassword);
  }
}
