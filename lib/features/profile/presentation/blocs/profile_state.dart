part of 'profile_bloc.dart';

abstract class ProfileState extends Equatable {
  const ProfileState();

  @override
  List<Object> get props => [];
}

class ProfileInitial extends ProfileState {}

class ProfileLoading extends ProfileState {}

class ProfileLoaded extends ProfileState {
  final UserEntity user;

  const ProfileLoaded(this.user);

  @override
  List<Object> get props => [user];
}

class ProfileError extends ProfileState {
  final String message;

  const ProfileError(this.message);

  @override
  List<Object> get props => [message];
}

class ProfileActionSuccess extends ProfileState {
  final String message;
  final UserEntity? user; // Optional, to keep showing data if needed

  const ProfileActionSuccess(this.message, {this.user});

  @override
  List<Object> get props => [message, if (user != null) user!];
}
