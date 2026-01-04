import 'package:dartz/dartz.dart';
import '../repositories/user_repository.dart';

class UpdateProfileUseCase {
  final UserRepository repository;

  UpdateProfileUseCase({required this.repository});

  Future<Either<String, bool>> call({required String name}) {
    return repository.updateProfile(name: name);
  }
}
