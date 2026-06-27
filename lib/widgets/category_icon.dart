// Maps backend category icon names (lucide) → Material icons, and renders a
// colored circular avatar. Used in transaction rows and the donut legend.
import 'package:flutter/material.dart';

/// Parse a "#RRGGBB" hex string to a Color, with a fallback.
Color colorFromHex(String? hex, {required Color fallback}) {
  if (hex != null && RegExp(r'^#([0-9a-fA-F]{6})$').hasMatch(hex)) {
    return Color(int.parse('FF${hex.substring(1)}', radix: 16));
  }
  return fallback;
}

/// Lucide icon name (from the seeded categories) → Material icon.
IconData iconForCategory(String? icon, String type) {
  switch (icon) {
    case 'utensils':
      return Icons.restaurant;
    case 'car':
      return Icons.directions_car;
    case 'shopping-bag':
      return Icons.shopping_bag;
    case 'receipt':
      return Icons.receipt_long;
    case 'wallet':
      return Icons.account_balance_wallet;
    case 'gift':
      return Icons.card_giftcard;
    case 'home':
      return Icons.home;
    case 'heart':
      return Icons.favorite;
    case 'plane':
      return Icons.flight;
    case 'book':
      return Icons.menu_book;
    case 'coffee':
      return Icons.coffee;
    default:
      // Fallback by transaction type when no/unknown icon.
      return type == 'income' ? Icons.south_west : Icons.north_east;
  }
}

class CategoryAvatar extends StatelessWidget {
  final String? icon;
  final String? color;
  final String type; // income | expense
  final double size;
  const CategoryAvatar({
    super.key,
    required this.icon,
    required this.color,
    required this.type,
    this.size = 40,
  });

  @override
  Widget build(BuildContext context) {
    final tint = colorFromHex(color,
        fallback: type == 'income'
            ? const Color(0xFF22C55E)
            : const Color(0xFF64748B));
    return Container(
      width: size,
      height: size,
      decoration: BoxDecoration(
        color: tint.withValues(alpha: 0.15),
        shape: BoxShape.circle,
      ),
      child: Icon(iconForCategory(icon, type), color: tint, size: size * 0.5),
    );
  }
}
