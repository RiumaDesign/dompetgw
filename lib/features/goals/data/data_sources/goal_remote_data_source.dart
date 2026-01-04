import 'package:supabase_flutter/supabase_flutter.dart';
import '../../data/models/goal_model.dart'; // Correct import

abstract class GoalRemoteDataSource {
  Future<List<GoalModel>> getGoals();
  Future<bool> addGoal(GoalModel goal);
  Future<bool> updateGoalProgress(int id, int newSavedAmount);
}

class GoalRemoteDataSourceImpl implements GoalRemoteDataSource {
  final SupabaseClient supabase;

  GoalRemoteDataSourceImpl({required this.supabase});

  @override
  Future<List<GoalModel>> getGoals() async {
    final response = await supabase.from('goals').select().order('created_at');
    return (response as List).map((e) => GoalModel.fromJson(e)).toList();
  }

  @override
  Future<bool> addGoal(GoalModel goal) async {
    await supabase.from('goals').insert(goal.toJson());
    return true;
  }

  @override
  Future<bool> updateGoalProgress(int id, int newSavedAmount) async {
    await supabase
        .from('goals')
        .update({'saved_amount': newSavedAmount})
        .eq('id', id);
    return true;
  }
}
