import 'package:get/get.dart';
import '../models/booking.dart';
import '../services/booking_service.dart';

class BookingController extends GetxController {
  final RxList<Booking> bookings = <Booking>[].obs;

  @override
  void onInit() {
    super.onInit();
    loadBookings();
  }

  Future<void> loadBookings() async {
    final list = await BookingService.loadBookings();
    bookings.assignAll(list);
  }

  Booking? findById(String id) {
    try {
      return bookings.firstWhere((b) => b.id == id);
    } catch (_) {
      return null;
    }
  }

  Future<void> acceptBooking(String id) async {
    final b = findById(id);
    if (b == null) return;
    b.status = BookingStatus.accepted;
    await BookingService.updateBooking(b);
    bookings.refresh();
  }

  Future<void> denyBooking(String id) async {
    final b = findById(id);
    if (b == null) return;
    b.status = BookingStatus.denied;
    await BookingService.updateBooking(b);
    bookings.refresh();
  }
}
