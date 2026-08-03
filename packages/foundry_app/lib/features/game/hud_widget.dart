import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../economy/currency/economy_provider.dart';

/// Top HUD showing coins, production rate, and order progress
class HudWidget extends ConsumerWidget {
  const HudWidget({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final economy = ref.watch(economyProvider);
    
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
      decoration: BoxDecoration(
        color: Colors.black.withOpacity(0.8),
        borderRadius: const BorderRadius.vertical(bottom: Radius.circular(16)),
      ),
      child: SafeArea(
        child: Row(
          mainAxisAlignment: MainAxisAlignment.spaceAround,
          children: [
            // Coins
            _buildInfoColumn(
              icon: Icons.monetization_on,
              label: 'Coins',
              value: '${economy.coins.toLocaleString()}',
              color: Colors.amber,
            ),
            
            // Production rate
            _buildInfoColumn(
              icon: Icons.factory,
              label: 'Production',
              value: '0/min', // Will be updated from game
              color: Colors.blue,
            ),
            
            // Order progress
            _buildInfoColumn(
              icon: Icons.shopping_cart,
              label: 'Order',
              value: '0/100', // Will be updated from game
              color: Colors.green,
            ),
          ],
        ),
      ),
    );
  }
  
  Widget _buildInfoColumn({
    required IconData icon,
    required String label,
    required String value,
    required Color color,
  }) {
    return Column(
      mainAxisSize: MainAxisSize.min,
      children: [
        Icon(icon, color: color, size: 24),
        const SizedBox(height: 4),
        Text(
          value,
          style: TextStyle(
            color: Colors.white,
            fontSize: 16,
            fontWeight: FontWeight.bold,
          ),
        ),
        Text(
          label,
          style: TextStyle(
            color: Colors.white.withOpacity(0.7),
            fontSize: 12,
          ),
        ),
      ],
    );
  }
}

/// Extension to format numbers with commas
extension IntExtension on int {
  String toLocaleString() {
    return toString().replaceAllMapped(
      RegExp(r'(\d{1,3})(?=(\d{3})+(?!\d))'),
      (Match m) => '${m[1]},',
    );
  }
}
