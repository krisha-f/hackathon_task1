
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

  // Polling
  String? _currentVenueId;
  RxBool isPollingActive = false.obs;
  RxInt pollCount = 0.obs;

  @override
  void onInit() {
    fetchVenues();
    super.onInit();
  }

  @override
  void onClose() {
    stopPolling();
    super.onClose();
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

  Future<void> fetchSlots(String venueId) async {
    stopPolling();
    _currentVenueId = venueId;
    slotStatus.value = RxStatus.loading();
    String dateFormatted = DateFormat('yyyy-MM-dd').format(selectedDate.value); // fixed YYYY -> yyyy

    final response = await api.getSlots(venueId, dateFormatted);
    if (response.status.hasError) {
      slotStatus.value = RxStatus.error('Error fetching time slots');
    } else {
      slots.assignAll(response.body['slots']);
      slotStatus.value = slots.isEmpty ? RxStatus.empty() : RxStatus.success();
      startPolling(venueId);
    }
  }

  void startPolling(String venueId) {
    if (isPollingActive.value) return;
    isPollingActive.value = true;
    pollCount.value = 0;
    _pollLoop(venueId);
  }

  void stopPolling() {
    isPollingActive.value = false;
  }

  Future<void> _pollLoop(String venueId) async {
    while (isPollingActive.value && _currentVenueId == venueId) {
      await Future.delayed(const Duration(seconds: 3));
      if (!isPollingActive.value) break;
      try {
        String dateFormatted = DateFormat('yyyy-MM-dd').format(selectedDate.value);
        final response = await api.getSlots(venueId, dateFormatted);
        if (response.statusCode == 200 && response.body != null) {
          final newSlots = response.body['slots'] as List;
          // Only update if different (optional)
          slots.assignAll(newSlots);
          pollCount.value++;
        }
      } catch (e) {
        //silent fail, keep polling
      }
    }
  }

  Future<bool> executeBooking(String venueId, String timeSlot) async {
    String dateFormatted = DateFormat('yyyy-MM-dd').format(selectedDate.value);

    final response = await api.postBooking({
      "venue_id": venueId,
      "slot_date": dateFormatted,
      "slot_time": timeSlot
    });

    if (response.statusCode == 201) {
      Get.snackbar('Success', 'Slot booked successfully!', snackPosition: SnackPosition.BOTTOM);
      await fetchSlots(venueId);
      return true;
    } else if (response.statusCode == 409) {
      Get.defaultDialog(
          title: "Slot Unavailable",
          middleText: "This slot was just taken by another user. Refreshing.",
          textConfirm: "OK",
          onConfirm: () {
            Get.back();
            fetchSlots(venueId);
          }
      );
      return false;
    } else {

      Get.snackbar('Error', response.body['error'] ?? 'Booking failed');
      return false;
    }
  }
}