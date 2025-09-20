import 'package:flutter/material.dart';

class NetworkStatusBanner extends StatelessWidget {
  final String message;
  final Color? backgroundColor;
  final Color? textColor;
  final IconData? icon;

  const NetworkStatusBanner({super.key, required this.message, this.backgroundColor, this.textColor, this.icon});

  @override
  Widget build(BuildContext context) {
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.all(12),
      decoration: BoxDecoration(
        color: backgroundColor ?? Colors.orange.shade100,
        border: Border.all(color: textColor ?? Colors.orange),
      ),
      child: Row(
        children: [
          Icon(icon ?? Icons.wifi_off, color: textColor ?? Colors.orange, size: 20),
          const SizedBox(width: 8),
          Expanded(
            child: Text(
              message,
              style: TextStyle(color: textColor ?? Colors.orange.shade800, fontWeight: FontWeight.w500),
            ),
          ),
        ],
      ),
    );
  }
}
