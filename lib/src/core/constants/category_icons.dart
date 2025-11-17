import 'package:flutter/material.dart';

const Map<String, IconData> categoryIconMap = {
  'groceries': Icons.shopping_cart_outlined,
  'entertainment': Icons.theater_comedy_outlined,
  'transport': Icons.directions_car_outlined,
  'rent': Icons.home_outlined,
  'shopping': Icons.shopping_bag_outlined,
  'gas': Icons.local_gas_station_outlined,
  'bills': Icons.receipt_long_outlined,
};

IconData categoryIcon(String name) {
  return categoryIconMap[name] ?? Icons.category_outlined;
}

