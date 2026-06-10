import 'package:get/get.dart';
import '../../data/providers/api_client.dart';

class BookingsController extends GetxController {
  final ApiClient api = Get.find<ApiClient>();
  final AuthController auth = Get.find<AuthController>();

  var userBookings = <dynamic>[].obs;
  final bookingStatus = RxStatus.loading().obs;

  @override
  void onInit() {
    fetchMyBookings();
    super.onInit();
  }

  void fetchMyBookings() async {
    bookingStatus.value = RxStatus.loading();
    final response = await api.getUserBookings(auth.currentUserId.value);

    if (response.status.hasError) {
      bookingStatus.value = RxStatus.error('Could not retrieve appointments');
    } else {
      userBookings.assignAll(response.body);
      bookingStatus.value = userBookings.isEmpty ? RxStatus.empty() : RxStatus.success();
    }
  }

  void cancelActiveBooking(String bookingId) async {
    final response = await api.deleteBooking(bookingId);
    if (response.statusCode == 200) {
      Get.snackbar('Canceled', 'Booking dropped cleanly.', snackPosition: SnackPosition.BOTTOM);
      fetchMyBookings(); // Clean state refresh loop
    } else {
      Get.snackbar('Error', 'Cancellation failed.');
    }
  }
}