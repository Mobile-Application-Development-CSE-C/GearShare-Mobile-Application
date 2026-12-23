class AppNotification {
  final String id;
  final String userId;
  final String title;
  final String message;
  final String
      type; // booking_confirmation, rental_reminder, return_reminder, tool_availability, booking_success
  final bool isRead;
  final String relatedBookingId;
  final String relatedToolId;
  final DateTime createdAt;

  const AppNotification({
    required this.id,
    required this.userId,
    required this.title,
    required this.message,
    required this.type,
    this.isRead = false,
    this.relatedBookingId = '',
    this.relatedToolId = '',
    required this.createdAt,
  });

  factory AppNotification.fromJson(Map<String, dynamic> json) {
    return AppNotification(
      id: (json['_id'] ?? json['id'] ?? '').toString(),
      userId: (json['userId'] ?? '').toString(),
      title: (json['title'] ?? '').toString(),
      message: (json['message'] ?? '').toString(),
      type: (json['type'] ?? 'booking_confirmation').toString(),
      isRead: json['isRead'] as bool? ?? false,
      relatedBookingId: (json['relatedBookingId'] ?? '').toString(),
      relatedToolId: (json['relatedToolId'] ?? '').toString(),
      createdAt: DateTime.tryParse((json['createdAt'] ?? '').toString()) ??
          DateTime.now(),
    );
  }

  Map<String, dynamic> toJson() => {
        if (id.isNotEmpty) '_id': id,
        'userId': userId,
        'title': title,
        'message': message,
        'type': type,
        'isRead': isRead,
        'relatedBookingId': relatedBookingId,
        'relatedToolId': relatedToolId,
      };

  AppNotification copyWith({bool? isRead}) {
    return AppNotification(
      id: id,
      userId: userId,
      title: title,
      message: message,
      type: type,
      isRead: isRead ?? this.isRead,
      relatedBookingId: relatedBookingId,
      relatedToolId: relatedToolId,
      createdAt: createdAt,
    );
  }
}
