import 'package:flutter_bloc/flutter_bloc.dart';
import '../../services/mock_api_service.dart';
import '../../services/network_service.dart';
import 'order_event.dart';
import 'order_state.dart';

class OrderBloc extends Bloc<OrderEvent, OrderState> {
  final MockApiService _apiService;
  static const int _limit = 20;

  OrderBloc(this._apiService) : super(OrderInitial()) {
    on<LoadOrders>(_onLoadOrders);
    on<LoadMoreOrders>(_onLoadMoreOrders);
    on<RetryOrdersLoad>(_onRetryOrdersLoad);
    on<RefreshOrders>(_onRefreshOrders);
  }

  Future<void> _onLoadOrders(LoadOrders event, Emitter<OrderState> emit) async {
    emit(OrderLoading());

    try {
      final orders = await _apiService.getOrders(page: 1, limit: _limit);
      final isOffline = !await NetworkService.isConnected();
      emit(OrderLoaded(orders: orders, hasReachedMax: orders.length < _limit, isOffline: isOffline, currentPage: 1));
    } catch (e) {
      emit(OrderError(e.toString()));
    }
  }

  Future<void> _onLoadMoreOrders(LoadMoreOrders event, Emitter<OrderState> emit) async {
    if (state is OrderLoaded) {
      final currentState = state as OrderLoaded;

      if (currentState.hasReachedMax) return;

      emit(OrderLoadingMore(currentState.orders, currentState.currentPage));

      try {
        final nextPage = currentState.currentPage + 1;
        final newOrders = await _apiService.getOrders(page: nextPage, limit: _limit);
        final isOffline = !await NetworkService.isConnected();

        emit(
          currentState.copyWith(
            orders: [...currentState.orders, ...newOrders],
            hasReachedMax: newOrders.length < _limit,
            isOffline: isOffline,
            currentPage: nextPage,
          ),
        );
      } catch (e) {
        emit(OrderError(e.toString()));
      }
    }
  }

  Future<void> _onRefreshOrders(RefreshOrders event, Emitter<OrderState> emit) async {
    add(LoadOrders());
  }

  Future<void> _onRetryOrdersLoad(RetryOrdersLoad event, Emitter<OrderState> emit) async {
    add(LoadOrders());
  }
}
