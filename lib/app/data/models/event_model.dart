// Model event/acara dari GET /api/v1/events
class EventModel {
  final int id;
  final String title;
  final String eventDate;
  final String location;
  final double price;
  final int quota;
  final int quotaRemaining;

  EventModel({
    required this.id,
    required this.title,
    required this.eventDate,
    required this.location,
    required this.price,
    required this.quota,
    required this.quotaRemaining,
  });

  factory EventModel.fromJson(Map<String, dynamic> json) => EventModel(
    id: (json['id'] as num).toInt(),
    title: json['title'] ?? '',
    eventDate: json['event_date'] ?? '',
    location: json['location'] ?? '',
    price: (json['price'] as num).toDouble(),
    quota: (json['quota'] as num).toInt(),
    quotaRemaining: (json['quota_remaining'] as num).toInt(),
  );
}
