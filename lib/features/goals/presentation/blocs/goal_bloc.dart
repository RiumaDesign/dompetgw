import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:equatable/equatable.dart';
import '../../domain/entities/goal.dart';
import '../../domain/repositories/goal_repository.dart';

// Events
abstract class GoalEvent extends Equatable {
  const GoalEvent();
  @override
  List<Object> get props => [];
}

class GetGoalsEvent extends GoalEvent {}

class AddGoalEvent extends GoalEvent {
  final Goal goal;
  const AddGoalEvent(this.goal);
  @override
  List<Object> get props => [goal];
}

class UpdateGoalProgressEvent extends GoalEvent {
  final int id;
  final int newSavedAmount;
  const UpdateGoalProgressEvent(this.id, this.newSavedAmount);
  @override
  List<Object> get props => [id, newSavedAmount];
}

// States
abstract class GoalState extends Equatable {
  const GoalState();
  @override
  List<Object> get props => [];
}

class GoalInitial extends GoalState {}

class GoalLoading extends GoalState {}

class GoalLoaded extends GoalState {
  final List<Goal> goals;
  const GoalLoaded(this.goals);
  @override
  List<Object> get props => [goals];
}

class GoalError extends GoalState {
  final String message;
  const GoalError(this.message);
  @override
  List<Object> get props => [message];
}

// Bloc
class GoalBloc extends Bloc<GoalEvent, GoalState> {
  final GoalRepository repository;

  GoalBloc({required this.repository}) : super(GoalInitial()) {
    on<GetGoalsEvent>((event, emit) async {
      emit(GoalLoading());
      final result = await repository.getGoals();
      result.fold(
        (failure) => emit(GoalError(failure)),
        (data) => emit(GoalLoaded(data)),
      );
    });

    on<AddGoalEvent>((event, emit) async {
      final result = await repository.addGoal(event.goal);
      result.fold(
        (failure) => emit(GoalError(failure)),
        (success) => add(GetGoalsEvent()),
      );
    });

    on<UpdateGoalProgressEvent>((event, emit) async {
      final result = await repository.updateGoalProgress(
        event.id,
        event.newSavedAmount,
      );
      result.fold(
        (failure) => emit(GoalError(failure)),
        (success) => add(GetGoalsEvent()),
      );
    });
  }
}
