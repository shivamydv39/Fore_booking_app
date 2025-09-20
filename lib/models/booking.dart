import 'dart:convert';

enum BookingStatus { pending, accepted, denied }

class Booking {
  final String id;
  final String clientName;
  final String pickupLocation;
  final String time;
  BookingStatus status;
  final double price;
  final String notes;

  Booking({
    required this.id,
    required this.clientName,
    required this.pickupLocation,
    required this.time,
    this.status = BookingStatus.pending,
    required this.price,
    this.notes = '',
  });

  factory Booking.fromJson(Map<String, dynamic> json) {
    return Booking(
      id: json['id'],
      clientName: json['clientName'],
      pickupLocation: json['pickupLocation'],
      time: json['time'],
      status: BookingStatus.values.firstWhere((e) => e.toString() == json['status'],
          orElse: () => BookingStatus.pending),
      price: (json['price'] as num).toDouble(),
      notes: json['notes'] ?? '',
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'id': id,
      'clientName': clientName,
      'pickupLocation': pickupLocation,
      'time': time,
      'status': status.toString(),
      'price': price,
      'notes': notes,
    };
  }

  static List<Booking> listFromJson(String jsonString) {
    final arr = json.decode(jsonString) as List<dynamic>;
    return arr.map((e) => Booking.fromJson(e as Map<String, dynamic>)).toList();
  }

  static String listToJson(List<Booking> bookings) {
    final arr = bookings.map((b) => b.toJson()).toList();
    return json.encode(arr);
  }
}
