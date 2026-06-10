import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'data/providers/api_client.dart';
import 'modules/venues/venue_controller.dart';
import 'modules/venues/venue_list_view.dart';

void main() {
  // Initialize Core Services & Controllers globally
  Get.put(AuthController());
  Get.put(ApiClient());
  Get.put(VenueController(Get.find<ApiClient>()));

  runApp(const QuickSlotApp());
}

class QuickSlotApp extends StatelessWidget {
  const QuickSlotApp({super.key});

  @override
  Widget build(BuildContext context) {
    return GetMaterialApp(
      title: 'QuickSlot',
      debugShowCheckedModeBanner: false,
      theme: ThemeData(
        //chnage
        colorScheme: ColorScheme.fromSeed(seedColor: Colors.blue),
        useMaterial3: true,
      ),
      home: const VenueListView(),
    );
  }
}