import 'package:get/get.dart';
import 'views/home_page.dart';
import 'views/booking_page.dart';
import 'views/booking_details_page.dart';
import 'views/settings_page.dart';

class Routes {
  static const home = '/';
  static const bookings = '/bookings';
  static const bookingDetails = '/booking-details';
  static const settings = '/settings';
}

class AppPages {
  static final pages = [
    GetPage(name: Routes.home, page: () => const HomePage()),
    GetPage(name: Routes.bookings, page: () => const BookingPage()),
    GetPage(name: Routes.bookingDetails, page: () =>  BookingDetailsPage()),
    GetPage(name: Routes.settings, page: () =>  SettingsPage()),
  ];
}
