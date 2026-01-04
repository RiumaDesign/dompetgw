part of 'profile_bloc.dart';

abstract class ProfileEvent extends Equatable {
  const ProfileEvent();

  @override
  List<Object> get props => [];
}

class GetProfileEvent extends ProfileEvent {}

class UpdateProfileEvent extends ProfileEvent {
  final String name;

  const UpdateProfileEvent(this.name);

  @override
  List<Object> get props => [name];
}

class ChangePasswordEvent extends ProfileEvent {
  final String newPassword;

  const ChangePasswordEvent(this.newPassword);

  @override
  List<Object> get props => [newPassword];
}
