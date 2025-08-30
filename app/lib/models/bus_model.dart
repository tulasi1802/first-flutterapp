import 'package:flutter/foundation.dart';

class BusModel {
  final String id;
  final String operatorName;
  final String source;
  final String destination;
  final DateTime departureTime;
  final DateTime arrivalTime;
  final String busType;
  final List<Map<String, dynamic>> seatMap; // seat objects with number, booked (bool)
  final double price;
  final double rating;
  final List<String> amenities;
  final String imageUrl;

  BusModel({
    required this.id,
    required this.operatorName,
    required this.source,
    required this.destination,
    required this.departureTime,
    required this.arrivalTime,
    required this.busType,
    required this.seatMap,
    required this.price,
    required this.rating,
    required this.amenities,
    required this.imageUrl,
  });
}
