import 'package:equatable/equatable.dart';

abstract class OrderEvent extends Equatable {
  @override
  List<Object?> get props => [];
}

class LoadOrders extends OrderEvent {}

class LoadMoreOrders extends OrderEvent {}

class RetryOrdersLoad extends OrderEvent {}

class RefreshOrders extends OrderEvent {}
