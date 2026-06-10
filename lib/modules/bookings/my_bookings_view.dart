import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'bookings_controller.dart';

class MyBookingsView extends StatelessWidget {
  const MyBookingsView({super.key});

  @override
  Widget build(BuildContext context) {
    final BookingsController controller = Get.put(BookingsController());


    return Scaffold(
      appBar: AppBar(title: const Text('My Scheduled Slots')),
      body: Obx(() {
        final status = controller.bookingStatus.value;

        if (status.isLoading) return const Center(child: CircularProgressIndicator());
        if (status.isError) return Center(child: Text(status.errorMessage ?? 'Error'));
        if (status.isEmpty) return const Center(child: Text('You haven\'t reserved slots yet.'));

        return ListView.builder(
          itemCount: controller.userBookings.length,
          padding: const EdgeInsets.all(12),
          itemBuilder: (context, index) {
            final b = controller.userBookings[index];
            return Card(
              child: ListTile(
                title: Text(b['venue_name']),
                subtitle: Text("Date: ${b['slot_date']} at ${b['slot_time']}"),
                trailing: IconButton(
                  icon: const Icon(Icons.cancel_outlined, color: Colors.red),
                  onPressed: () => _confirmCancellation(context, controller, b['id']),
                ),
              ),
            );
          },
        );
      }),
    );
  }

  void _confirmCancellation(BuildContext context, BookingsController ctrl, String id) {
    Get.defaultDialog(
        title: "Cancel Booking?",
        middleText: "This slot will instantly open up for other users.",
        textCancel: "Keep It",
        textConfirm: "Cancel Anyway",
        confirmTextColor: Colors.white,
        buttonColor: Colors.red,
        onConfirm: () {
          Get.back();
          ctrl.cancelActiveBooking(id);
        }
    );
  }
}