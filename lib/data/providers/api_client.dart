import 'package:get/get.dart';

class ApiClient extends GetConnect {
  @override
  void onInit() {
    // Modify URL based on target platform deployment (10.0.2.2 for Android emulator)
    baseUrl = 'http://192.168.171.196:3000';

    httpClient.addRequestModifier<dynamic>((request) {
      final authController = Get.find<AuthController>();
      request.headers['X-User-Id'] = authController.currentUserId.value;
      return request;
    });
    super.onInit();
  }

  Future<Response> getVenues() => get('/venues');
  Future<Response> getSlots(String venueId, String date) => get('/venues/$venueId/slots?date=$date');
  Future<Response> postBooking(Map<String, dynamic> data) => post('/bookings', data);
  Future<Response> getUserBookings(String userId) => get('/users/$userId/bookings');
  Future<Response> deleteBooking(String bookingId) => delete('/bookings/$bookingId');
}

class AuthController extends GetxController {
  var currentUserId = 'user_01'.obs; // Fast Switch Mock Authentication Hook
}