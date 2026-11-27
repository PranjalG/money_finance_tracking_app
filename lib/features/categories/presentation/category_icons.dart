import 'package:material_ui/material_ui.dart';

/// Icons a category can use, by the key stored in the database. Keys stay
/// stable; only this map decides how they look.
const categoryIcons = <String, IconData>{
  'restaurant': Icons.restaurant_rounded,
  'coffee': Icons.local_cafe_rounded,
  'shopping_cart': Icons.shopping_cart_rounded,
  'shopping_bag': Icons.shopping_bag_rounded,
  'directions_car': Icons.directions_car_rounded,
  'fuel': Icons.local_gas_station_rounded,
  'flight': Icons.flight_rounded,
  'home': Icons.home_rounded,
  'receipt': Icons.receipt_long_rounded,
  'phone': Icons.phone_android_rounded,
  'wifi': Icons.wifi_rounded,
  'movie': Icons.movie_rounded,
  'medical': Icons.medical_services_rounded,
  'fitness': Icons.fitness_center_rounded,
  'school': Icons.school_rounded,
  'child': Icons.child_friendly_rounded,
  'pets': Icons.pets_rounded,
  'gift': Icons.card_giftcard_rounded,
  'work': Icons.work_rounded,
  'laptop': Icons.laptop_mac_rounded,
  'trending_up': Icons.trending_up_rounded,
  'savings': Icons.savings_rounded,
  'more': Icons.more_horiz_rounded,
};

/// Colors offered when creating or editing a category.
const categoryColors = <int>[
  0xFFF97316,
  0xFFF59E0B,
  0xFF10B981,
  0xFF06B6D4,
  0xFF3B82F6,
  0xFF6366F1,
  0xFF8B5CF6,
  0xFFEC4899,
  0xFFEF4444,
  0xFF64748B,
];

IconData categoryIcon(String key) =>
    categoryIcons[key] ?? Icons.more_horiz_rounded;

/// A round badge with the category's icon on a tint of its color.
class CategoryAvatar extends StatelessWidget {
  const CategoryAvatar({
    super.key,
    required this.iconKey,
    required this.color,
    this.size = 48,
  });

  final String iconKey;
  final int color;
  final double size;

  @override
  Widget build(BuildContext context) {
    final base = Color(color);
    final dark = Theme.of(context).brightness == Brightness.dark;
    return Container(
      width: size,
      height: size,
      decoration: BoxDecoration(
        shape: BoxShape.circle,
        color: base.withValues(alpha: dark ? 0.24 : 0.14),
      ),
      child: Icon(categoryIcon(iconKey), color: base, size: size * 0.5),
    );
  }
}
