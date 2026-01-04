import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:equatable/equatable.dart';
import '../../domain/entities/user_entity.dart';
import '../../domain/use_cases/get_profile.dart';
import '../../domain/use_cases/update_profile.dart';
import '../../domain/use_cases/change_password.dart';

part 'profile_event.dart';
part 'profile_state.dart';

class ProfileBloc extends Bloc<ProfileEvent, ProfileState> {
  final GetProfileUseCase getProfile;
  final UpdateProfileUseCase updateProfile;
  final ChangePasswordUseCase changePassword;

  ProfileBloc({
    required this.getProfile,
    required this.updateProfile,
    required this.changePassword,
  }) : super(ProfileInitial()) {
    on<GetProfileEvent>(_onGetProfile);
    on<UpdateProfileEvent>(_onUpdateProfile);
    on<ChangePasswordEvent>(_onChangePassword);
  }

  Future<void> _onGetProfile(
    GetProfileEvent event,
    Emitter<ProfileState> emit,
  ) async {
    emit(ProfileLoading());
    final result = await getProfile();
    result.fold(
      (failure) => emit(ProfileError(failure)),
      (user) => emit(ProfileLoaded(user)),
    );
  }

  Future<void> _onUpdateProfile(
    UpdateProfileEvent event,
    Emitter<ProfileState> emit,
  ) async {
    emit(ProfileLoading());
    final result = await updateProfile(name: event.name);
    result.fold((failure) => emit(ProfileError(failure)), (success) {
      emit(const ProfileActionSuccess("Profile updated successfully"));
      add(GetProfileEvent());
    });
  }

  Future<void> _onChangePassword(
    ChangePasswordEvent event,
    Emitter<ProfileState> emit,
  ) async {
    emit(ProfileLoading());
    final result = await changePassword(event.newPassword);
    result.fold((failure) => emit(ProfileError(failure)), (success) {
      emit(const ProfileActionSuccess("Password changed successfully"));
      add(GetProfileEvent());
    });
  }
}
