import 'package:equatable/equatable.dart';
import '../../models/user.dart';

abstract class ProfileState extends Equatable {
  @override
  List<Object?> get props => [];
}

class ProfileInitial extends ProfileState {}

class ProfileLoading extends ProfileState {}

class ProfileLoaded extends ProfileState {
  final User user;
  final bool isOffline;

  ProfileLoaded(this.user, {this.isOffline = false});

  @override
  List<Object> get props => [user, isOffline];
}

class ProfileError extends ProfileState {
  final String message;
  final bool canRetry;

  ProfileError(this.message, {this.canRetry = true});

  @override
  List<Object> get props => [message, canRetry];
}

class ProfileUpdating extends ProfileState {
  final User user;

  ProfileUpdating(this.user);

  @override
  List<Object> get props => [user];
}
