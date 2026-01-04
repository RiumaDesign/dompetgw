import 'package:dartz/dartz.dart';
import '../../domain/entities/goal.dart';
import '../../domain/repositories/goal_repository.dart';
import '../data_sources/goal_remote_data_source.dart';
import '../models/goal_model.dart';

class GoalRepositoryImpl implements GoalRepository {
  final GoalRemoteDataSource remoteDataSource;

  GoalRepositoryImpl({required this.remoteDataSource});

  @override
  Future<Either<String, List<Goal>>> getGoals() async {
    try {
      final result = await remoteDataSource.getGoals();
      return Right(result);
    } catch (e) {
      return Left(e.toString());
    }
  }

  @override
  Future<Either<String, bool>> addGoal(Goal goal) async {
    try {
      final model = GoalModel(
        title: goal.title,
        description: goal.description,
        targetAmount: goal.targetAmount,
        savedAmount: goal.savedAmount,
      );
      await remoteDataSource.addGoal(model);
      return const Right(true);
    } catch (e) {
      return Left(e.toString());
    }
  }

  @override
  Future<Either<String, bool>> updateGoalProgress(
    int id,
    int newSavedAmount,
  ) async {
    try {
      await remoteDataSource.updateGoalProgress(id, newSavedAmount);
      return const Right(true);
    } catch (e) {
      return Left(e.toString());
    }
  }
}
