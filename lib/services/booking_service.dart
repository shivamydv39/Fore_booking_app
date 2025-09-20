import 'package:shared_preferences/shared_preferences.dart';
import 'package:uuid/uuid.dart';
import '../models/booking.dart';

class BookingService {
  static const _storageKey = 'bookings_v1';
  static SharedPreferences? _prefs;

  static Future<void> init() async {
    _prefs = await SharedPreferences.getInstance();
    if (!_prefs!.containsKey(_storageKey)) {
      // Create fake bookings
      final List<Booking> demo = List.generate(6, (i) {
        return Booking(
          id: const Uuid().v4(),
          clientName: 'Client ${i + 1}',
          pickupLocation: 'Location ${i + 1}, City',
          time: DateTime.now().add(Duration(minutes: 10 * (i + 1))).toIso8601String(),
          price: 100.0 + i * 25,
          notes: 'Notes for booking ${i + 1}',
        );
      });
      await saveBookings(demo);
    }
  }

  static Future<List<Booking>> loadBookings() async {
    final json = _prefs!.getString(_storageKey);
    if (json == null || json.isEmpty) return [];
    return Booking.listFromJson(json);
  }

  static Future<void> saveBookings(List<Booking> bookings) async {
    final json = Booking.listToJson(bookings);
    await _prefs!.setString(_storageKey, json);
  }

  static Future<void> updateBooking(Booking updated) async {
    final list = await loadBookings();
    final idx = list.indexWhere((b) => b.id == updated.id);
    if (idx >= 0) {
      list[idx] = updated;
      await saveBookings(list);
    }
  }
}
