import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'venue_controller.dart';
import 'package:intl/intl.dart';

class VenueDetailView extends StatelessWidget {
  final Map<String, dynamic> venue = Get.arguments;
  final VenueController controller = Get.find<VenueController>();

  VenueDetailView({super.key}) {
    controller.fetchSlots(venue['id']);
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(

      appBar: AppBar(title: Text(venue['name'])),
      body: Column(
        children: [
          // Date Selector Strip
          Obx(() => ListTile(
            title: Text("Date: ${DateFormat('yyyy-MM-dd').format(controller.selectedDate.value)}"),
            trailing: const Icon(Icons.calendar_today),
            onTap: () async {
              DateTime? picked = await showDatePicker(
                context: context,
                initialDate: controller.selectedDate.value,
                firstDate: DateTime.now(),
                lastDate: DateTime.now().add(const Duration(days: 14)),
              );
              if (picked != null) {
                controller.selectedDate.value = picked;
                controller.fetchSlots(venue['id']);
              }
            },
          )),

          // Inside Scaffold body, after date selector, add:
          Obx(() {
            if (controller.isPollingActive.value) {
              return Container(
                color: Colors.green.withOpacity(0.1),
                child: Row(
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: [
                    Icon(Icons.sync, size: 14, color: Colors.green),
                    SizedBox(width: 4),
                    Text("Live updates active", style: TextStyle(fontSize: 12)),
                  ],
                ),
              );
            } else {
              return SizedBox.shrink();
            }
          }),
          const Divider(),
          // Reactive Slots Component State Switch
          Expanded(
            child: Obx(() {
              final status = controller.slotStatus.value;
              if (status.isLoading) return const Center(child: CircularProgressIndicator());
              if (status.isError) return Center(child: Text(status.errorMessage ?? 'Error'));
              if (status.isEmpty) return const Center(child: Text('No operational slots listed.'));

              return GridView.builder(
                padding: const EdgeInsets.all(16),
                gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
                    crossAxisCount: 3, crossAxisSpacing: 12, mainAxisSpacing: 12, childAspectRatio: 2.2
                ),
                itemCount: controller.slots.length,
                itemBuilder: (context, index) {
                  final slot = controller.slots[index];
                  bool isBooked = slot['status'] == 'booked';

                  return GestureDetector(
                    onTap: isBooked ? null : () => _confirmBookingDialog(slot['time']),
                    child: Container(
                      decoration: BoxDecoration(
                        //chnage
                          color: isBooked ? Colors.grey[300] : Colors.blue[50],
                          borderRadius: BorderRadius.circular(8),
                          //chnage

                          border: Border.all(color: isBooked ? Colors.transparent : Colors.blue)
                      ),
                      child: Center(
                        child: Text(
                          slot['time'],
                          style: TextStyle(
                              fontWeight: FontWeight.bold,
                              //chnage
                              color: isBooked ? Colors.grey[600] : Colors.blue[900]
                          ),
                        ),
                      ),
                    ),
                  );
                },
              );
            }),
          )
        ],
      ),
    );
  }

  void _confirmBookingDialog(String timeSlot) {
    Get.defaultDialog(
        title: "Confirm Booking",
        middleText: "Do you want to book this slot for $timeSlot?",
        textCancel: "Cancel",
        textConfirm: "Confirm",
        onConfirm: () async {
          Get.back(); // Dismiss alert dialog
          await controller.executeBooking(venue['id'], timeSlot);
        }
    );
  }
}