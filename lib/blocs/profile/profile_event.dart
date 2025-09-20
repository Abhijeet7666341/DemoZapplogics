import 'package:equatable/equatable.dart';
import '../../models/user.dart';

abstract class ProfileEvent extends Equatable {
  @override
  List<Object?> get props => [];
}

class LoadProfile extends ProfileEvent {}

class UpdateProfile extends ProfileEvent {
  final User user;

  UpdateProfile(this.user);

  @override
  List<Object> get props => [user];
}

class UpdateAvatar extends ProfileEvent {
  final String avatarPath;

  UpdateAvatar(this.avatarPath);

  @override
  List<Object> get props => [avatarPath];
}

class RetryProfileLoad extends ProfileEvent {}
