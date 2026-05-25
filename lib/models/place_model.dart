import 'package:flutter/material.dart';

class PlaceModel {
  const PlaceModel({
    required this.id,
    required this.name,
    required this.category,
    required this.address,
    required this.latitude,
    required this.longitude,
    required this.rating,
    required this.icon,
  });

  final String id;
  final String name;
  final String category;
  final String address;
  final double latitude;
  final double longitude;
  final double rating;
  final IconData icon;
}

const seedPlaces = [
  PlaceModel(
    id: 'mega',
    name: 'Mega Alma-Ata',
    category: 'Торговый центр',
    address: 'Розыбакиева 247А',
    latitude: 43.2048,
    longitude: 76.8942,
    rating: 4.5,
    icon: Icons.shopping_bag,
  ),
  PlaceModel(
    id: 'coffee',
    name: 'Urban Coffee',
    category: 'Кафе',
    address: 'Достык 84',
    latitude: 43.2421,
    longitude: 76.9563,
    rating: 4.7,
    icon: Icons.restaurant,
  ),
  PlaceModel(
    id: 'atm',
    name: 'Halyk Bank ATM',
    category: 'Банкомат',
    address: 'Сейфуллина 500',
    latitude: 43.2530,
    longitude: 76.9286,
    rating: 4.0,
    icon: Icons.local_atm,
  ),
];
