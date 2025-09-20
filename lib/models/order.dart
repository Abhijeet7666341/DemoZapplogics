import 'package:equatable/equatable.dart';
import 'order_item.dart';

class Order extends Equatable {
  final String id;
  final DateTime date;
  final double amount;
  final String status;
  final String currency;
  final List<OrderItem> items;

  const Order({
    required this.id,
    required this.date,
    required this.amount,
    required this.status,
    this.currency = 'USD',
    required this.items,
  });

  factory Order.fromJson(Map<String, dynamic> json) {
    return Order(
      id: json['id'] as String,
      date: DateTime.parse(json['date'] as String),
      amount: (json['amount'] as num).toDouble(),
      status: json['status'] as String,
      currency: json['currency'] as String? ?? 'USD',
      items: (json['items'] as List<dynamic>).map((item) => OrderItem.fromJson(item as Map<String, dynamic>)).toList(),
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'id': id,
      'date': date.toIso8601String(),
      'amount': amount,
      'status': status,
      'currency': currency,
      'items': items.map((item) => item.toJson()).toList(),
    };
  }

  @override
  List<Object> get props => [id, date, amount, status, currency, items];
}
