import 'package:dartz/dartz.dart';
import '../../domain/entities/goal.dart';

abstract class GoalRepository {
  Future<Either<String, List<Goal>>> getGoals();
  Future<Either<String, bool>> addGoal(Goal goal);
  Future<Either<String, bool>> updateGoalProgress(int id, int newSavedAmount);
}
