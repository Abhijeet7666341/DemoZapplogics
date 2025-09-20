import 'package:equatable/equatable.dart';
import '../../models/order.dart';

abstract class OrderState extends Equatable {
  @override
  List<Object?> get props => [];
}

class OrderInitial extends OrderState {}

class OrderLoading extends OrderState {}

class OrderLoaded extends OrderState {
  final List<Order> orders;
  final bool hasReachedMax;
  final bool isOffline;
  final int currentPage;

  OrderLoaded({required this.orders, this.hasReachedMax = false, this.isOffline = false, this.currentPage = 1});

  OrderLoaded copyWith({List<Order>? orders, bool? hasReachedMax, bool? isOffline, int? currentPage}) {
    return OrderLoaded(
      orders: orders ?? this.orders,
      hasReachedMax: hasReachedMax ?? this.hasReachedMax,
      isOffline: isOffline ?? this.isOffline,
      currentPage: currentPage ?? this.currentPage,
    );
  }

  @override
  List<Object> get props => [orders, hasReachedMax, isOffline, currentPage];
}

class OrderError extends OrderState {
  final String message;
  final bool canRetry;

  OrderError(this.message, {this.canRetry = true});

  @override
  List<Object> get props => [message, canRetry];
}

class OrderLoadingMore extends OrderState {
  final List<Order> orders;
  final int currentPage;

  OrderLoadingMore(this.orders, this.currentPage);

  @override
  List<Object> get props => [orders, currentPage];
}
