import 'package:get/get.dart';
import '../../data/providers/api_client.dart';
import 'package:intl/intl.dart';

class VenueController extends GetxController {
  final ApiClient api;
  VenueController(this.api);

  var venues = <dynamic>[].obs;
  var slots = <dynamic>[].obs;
  var selectedDate = DateTime.now().obs;

  final venueStatus = RxStatus.loading().obs;
  final slotStatus = RxStatus.empty().obs;

  @override
  void onInit() {
    fetchVenues();
    super.onInit();
  }

  void fetchVenues() async {
    venueStatus.value = RxStatus.loading();
    final response = await api.getVenues();
    if (response.status.hasError) {
      venueStatus.value = RxStatus.error('Failed to load sporting venues');
    } else {
      venues.assignAll(response.body);
      venueStatus.value = venues.isEmpty ? RxStatus.empty() : RxStatus.success();
    }
  }

  void fetchSlots(String venueId) async {
    slotStatus.value = RxStatus.loading();
    String dateFormatted = DateFormat('YYYY-MM-DD').format(selectedDate.value);

    final response = await api.getSlots(venueId, dateFormatted);
    if (response.status.hasError) {
      slotStatus.value = RxStatus.error('Error fetching time slots');
    } else {
      slots.assignAll(response.body['slots']);
      slotStatus.value = slots.isEmpty ? RxStatus.empty() : RxStatus.success();
    }
  }

  Future<bool> executeBooking(String venueId, String timeSlot) async {
    String dateFormatted = DateFormat('YYYY-MM-DD').format(selectedDate.value);

    final response = await api.postBooking({
      "venue_id": venueId,
      "slot_date": dateFormatted,
      "slot_time": timeSlot
    });

    if (response.statusCode == 201) {
      Get.snackbar('Success', 'Slot booked successfully!', snackPosition: SnackPosition.BOTTOM);
      fetchSlots(venueId); // Refresh layout implicitly
      return true;
    } else if (response.statusCode == 409) {
      // Concurrency Hit: Double-booking caught gracefully
      Get.defaultDialog(
          title: "Slot Unavailable",
          middleText: "This slot was just taken by another user. Refreshing availability grid.",
          textConfirm: "OK",
          onConfirm: () {
            Get.back();
            fetchSlots(venueId); // Force Refresh Layout
          }
      );
      return false;
    } else {
      Get.snackbar('Error', response.body['error'] ?? 'Booking process failed');
      return false;
    }
  }
}