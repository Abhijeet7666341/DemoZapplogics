import 'package:flutter_bloc/flutter_bloc.dart';
import '../../services/mock_api_service.dart';
import '../../services/network_service.dart';
import 'profile_event.dart';
import 'profile_state.dart';

class ProfileBloc extends Bloc<ProfileEvent, ProfileState> {
  final MockApiService _apiService;

  ProfileBloc(this._apiService) : super(ProfileInitial()) {
    on<LoadProfile>(_onLoadProfile);
    on<UpdateProfile>(_onUpdateProfile);
    on<UpdateAvatar>(_onUpdateAvatar);
    on<RetryProfileLoad>(_onRetryProfileLoad);
  }

  Future<void> _onLoadProfile(LoadProfile event, Emitter<ProfileState> emit) async {
    emit(ProfileLoading());
    try {
      final user = await _apiService.getUser();
      final isOffline = !await NetworkService.isConnected();
      emit(ProfileLoaded(user, isOffline: isOffline));
    } catch (e) {
      emit(ProfileError(e.toString()));
    }
  }

  Future<void> _onUpdateProfile(UpdateProfile event, Emitter<ProfileState> emit) async {
    emit(ProfileUpdating(event.user));

    try {
      final updatedUser = await _apiService.updateUser(event.user);
      final isOffline = !await NetworkService.isConnected();
      emit(ProfileLoaded(updatedUser, isOffline: isOffline));
    } catch (e) {
      emit(ProfileError(e.toString()));
    }
  }

  Future<void> _onUpdateAvatar(UpdateAvatar event, Emitter<ProfileState> emit) async {
    if (state is ProfileLoaded) {
      final currentUser = (state as ProfileLoaded).user;
      final updatedUser = currentUser.copyWith(avatar: event.avatarPath);
      add(UpdateProfile(updatedUser));
    }
  }

  Future<void> _onRetryProfileLoad(RetryProfileLoad event, Emitter<ProfileState> emit) async {
    add(LoadProfile());
  }
}
