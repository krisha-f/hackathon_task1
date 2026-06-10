import 'package:get/get.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'dart:convert';
import '../../data/providers/api_client.dart';

class BookingsController extends GetxController {
  final ApiClient api = Get.find<ApiClient>();
  final AuthController auth = Get.find<AuthController>();

  var userBookings = <dynamic>[].obs;
  final bookingStatus = RxStatus.loading().obs;
  late SharedPreferences _prefs;

  @override
  void onInit() async {
    _prefs = await SharedPreferences.getInstance();
    _loadFromCache();
    fetchMyBookings();
    super.onInit();
  }

  void _loadFromCache() {
    final String? cached = _prefs.getString('bookings_${auth.currentUserId.value}');
    if (cached != null) {
      final List<dynamic> cachedList = jsonDecode(cached);
      userBookings.assignAll(cachedList);
      bookingStatus.value = userBookings.isEmpty ? RxStatus.empty() : RxStatus.success();
    }
  }

  void _saveToCache(List<dynamic> bookings) {
    _prefs.setString('bookings_${auth.currentUserId.value}', jsonEncode(bookings));
  }

  void fetchMyBookings() async {
    bookingStatus.value = RxStatus.loading();
    final response = await api.getUserBookings(auth.currentUserId.value);

    if (response.status.hasError) {
      // If network error but we have cache, keep cache; else show error
      if (userBookings.isEmpty) {
        bookingStatus.value = RxStatus.error('No connection and no cached bookings');
      } else {
        bookingStatus.value = RxStatus.success(); // keep showing cached
        Get.snackbar('Offline Mode', 'Showing cached bookings', snackPosition: SnackPosition.BOTTOM);
      }
    } else {
      userBookings.assignAll(response.body);
      _saveToCache(response.body);
      bookingStatus.value = userBookings.isEmpty ? RxStatus.empty() : RxStatus.success();
    }
  }

  void cancelActiveBooking(String bookingId) async {
    final response = await api.deleteBooking(bookingId);
    if (response.statusCode == 200) {
      Get.snackbar('Canceled', 'Booking removed.', snackPosition: SnackPosition.BOTTOM);
      fetchMyBookings();

    } else if (response.status.hasError) {
      Get.snackbar('Error', 'Cannot cancel – offline? Try again later.', snackPosition: SnackPosition.BOTTOM);
    } else {
      Get.snackbar('Error', 'Cancellation failed.');
    }
  }
}