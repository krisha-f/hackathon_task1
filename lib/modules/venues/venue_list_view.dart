import 'package:flutter/material.dart';
import 'package:get/get.dart';
import '../../data/providers/api_client.dart';
import 'venue_controller.dart';
import 'venue_detail_view.dart';
import '../bookings/my_bookings_view.dart';

class VenueListView extends StatelessWidget {
  const VenueListView({super.key});

  @override
  Widget build(BuildContext context) {
    final VenueController controller = Get.find<VenueController>();
    final AuthController authController = Get.find<AuthController>();

    return Scaffold(
      appBar: AppBar(
        title: const Text('QuickSlot Venues'),
        actions: [
          // Simulated Quick User-Switch Hook for testing live concurrency
          Obx(() => DropdownButton<String>(
            value: authController.currentUserId.value,
            items: const [
              DropdownMenuItem(value: 'user_01', child: Text('User 1 ')),
              DropdownMenuItem(value: 'user_02', child: Text('User 2 ')),
            ],
            onChanged: (val) {
              if (val != null) authController.currentUserId.value = val;
            },
          )),
          IconButton(
            icon: const Icon(Icons.bookmark_added),
            onPressed: () => Get.to(() => const MyBookingsView()),
          )
        ],
      ),
      body: RefreshIndicator(
        onRefresh: () async => controller.fetchVenues(),
        child: Obx(() {
          final status = controller.venueStatus.value;

          // 1. Loading State Layout
          if (status.isLoading) {
            return const Center(child: CircularProgressIndicator());
          }
          // 2. Error State Layout
          if (status.isError) {
            return Center(
              child: Column(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  Text(status.errorMessage ?? 'Error fetching data', style: const TextStyle(color: Colors.red)),
                  const SizedBox(height: 12),
                  ElevatedButton(onPressed: () => controller.fetchVenues(), child: const Text('Retry')),
                ],
              ),
            );
          }
          // 3. Empty State Layout
          if (status.isEmpty) {
            return const Center(child: Text('No arenas available at this time.'));
          }

          // 4. Success State Content List
          return ListView.builder(
            itemCount: controller.venues.length,
            padding: const EdgeInsets.all(12),
            itemBuilder: (context, index) {
              final venue = controller.venues[index];
              return Card(
                elevation: 2,
                margin: const EdgeInsets.symmetric(vertical: 6),
                child: ListTile(
                  leading: CircleAvatar(
                    //chnage
                    backgroundColor: Colors.blue[100],
                    //chnage

                    child: Icon(venue['type'] == 'Badminton' ? Icons.sports_tennis : Icons.sports_soccer, color: Colors.blue[900]),
                  ),
                  title: Text(venue['name'], style: const TextStyle(fontWeight: FontWeight.bold)),
                  subtitle: Text("${venue['type']} • ${venue['location']}"),
                  trailing: const Icon(Icons.chevron_right),
                  onTap: () => Get.to(() => VenueDetailView(), arguments: venue),
                ),
              );
            },
          );
        }),
      ),
    );
  }
}