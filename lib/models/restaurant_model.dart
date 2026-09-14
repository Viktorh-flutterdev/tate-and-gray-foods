import 'package:flutter/material.dart';

class Restaurant {
  final String name;
  final String cuisine;
  final double rating;
  final double distanceKm;
  final String deliveryTime;
  final bool isOpen;
  final IconData icon;
  final Color iconBackgroundColor;

  const Restaurant({
    required this.name,
    required this.cuisine,
    required this.rating,
    required this.distanceKm,
    required this.deliveryTime,
    required this.isOpen,
    required this.icon,
    required this.iconBackgroundColor,
  });
}