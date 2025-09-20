import 'package:demo/widgets/network_status_banner.dart';
import 'package:demo/widgets/order_card.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

import '../blocs/order/order_bloc.dart';
import '../blocs/order/order_state.dart';
import '../blocs/order/order_event.dart';

class OrderHistoryScreen extends StatefulWidget {
  const OrderHistoryScreen({super.key});

  @override
  State<OrderHistoryScreen> createState() => _OrderHistoryScreenState();
}

class _OrderHistoryScreenState extends State<OrderHistoryScreen> {
  final ScrollController _scrollController = ScrollController();

  @override
  void initState() {
    super.initState();
    _scrollController.addListener(_onScroll);
  }

  @override
  void dispose() {
    _scrollController.dispose();
    super.dispose();
  }

  void _onScroll() {
    if (_isBottom && context.read<OrderBloc>().state is OrderLoaded) {
      context.read<OrderBloc>().add(LoadMoreOrders());
    }
  }

  bool get _isBottom {
    if (!_scrollController.hasClients) return false;
    final maxScroll = _scrollController.position.maxScrollExtent;
    final currentScroll = _scrollController.offset;
    return currentScroll >= (maxScroll * 0.9);
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Order History'),
        actions: [
          IconButton(icon: const Icon(Icons.refresh), onPressed: () => context.read<OrderBloc>().add(RefreshOrders())),
        ],
      ),
      body: BlocBuilder<OrderBloc, OrderState>(
        builder: (context, state) {
          return Column(
            children: [
              if ((state is OrderLoaded && state.isOffline))
                const NetworkStatusBanner(message: 'Showing cached orders'),

              Expanded(child: _buildContent(context, state)),
            ],
          );
        },
      ),
    );
  }

  Widget _buildContent(BuildContext context, OrderState state) {
    if (state is OrderLoading) {
      return const Center(child: CircularProgressIndicator());
    }

    if (state is OrderError) {
      return Center(
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            const Icon(Icons.error_outline, size: 64, color: Colors.red),
            const SizedBox(height: 16),
            Text('Error: ${state.message}', textAlign: TextAlign.center, style: const TextStyle(fontSize: 16)),
            const SizedBox(height: 16),
            if (state.canRetry)
              ElevatedButton(
                onPressed: () => context.read<OrderBloc>().add(RetryOrdersLoad()),
                child: const Text('Retry'),
              ),
          ],
        ),
      );
    }

    if (state is OrderLoaded || state is OrderLoadingMore) {
      final orders = state is OrderLoaded ? (state as OrderLoaded).orders : (state as OrderLoadingMore).orders;
      final hasReachedMax = state is OrderLoaded ? (state as OrderLoaded).hasReachedMax : false;

      if (orders.isEmpty) {
        return const Center(
          child: Column(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              Icon(Icons.shopping_bag_outlined, size: 64, color: Colors.grey),
              SizedBox(height: 16),
              Text('No orders found', style: TextStyle(fontSize: 18, color: Colors.grey)),
            ],
          ),
        );
      }

      return RefreshIndicator(
        onRefresh: () async {
          context.read<OrderBloc>().add(RefreshOrders());
        },
        child: ListView.builder(
          controller: _scrollController,
          padding: const EdgeInsets.all(16),
          itemCount: orders.length + (hasReachedMax ? 0 : 1),
          itemBuilder: (context, index) {
            if (index >= orders.length) {
              return const Center(
                child: Padding(padding: EdgeInsets.all(16), child: CircularProgressIndicator()),
              );
            }

            return OrderCard(order: orders[index]);
          },
        ),
      );
    }

    return Container();
  }
}
