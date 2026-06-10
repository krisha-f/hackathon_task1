class Slot {
  final String id;
  final String venueId;
  final String startTime; // e.g., "06:00 AM"
  final String endTime;   // e.g., "07:00 AM"
  final String date;      // YYYY-MM-DD
  final bool isAvailable;
  final String? bookedBy;

  Slot({
    required this.id,
    required this.venueId,
    required this.startTime,
    required this.endTime,
    required this.date,
    required this.isAvailable,
    this.bookedBy,
  });

  factory Slot.fromJson(Map<String, dynamic> json) {
    return Slot(
      id: json['id'].toString(),
      venueId: json['venue_id'].toString(),
      startTime: json['start_time'],
      endTime: json['end_time'],
      date: json['date'],
      isAvailable: json['is_available'] ?? true,
      bookedBy: json['booked_by']?.toString(),
    );
  }

  // Helper to show time range in UI
  String get timeRange => "$startTime - $endTime";
}