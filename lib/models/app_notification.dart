class AppNotification {
  const AppNotification({
    required this.id,
    required this.userId,
    required this.title,
    required this.message,
    required this.type,
    required this.createdAt,
    this.isRead = false,
    this.bookingId,
  });

  final String id;
  final String userId;
  final String title;
  final String message;
  final String type; // confirmation, cancellation, payment, completion
  final DateTime createdAt;
  final bool isRead;
  final String? bookingId;

  AppNotification copyWith({bool? isRead}) {
    return AppNotification(
      id: id,
      userId: userId,
      title: title,
      message: message,
      type: type,
      createdAt: createdAt,
      isRead: isRead ?? this.isRead,
      bookingId: bookingId,
    );
  }

  Map<String, dynamic> toJson() => {
        'id': id,
        'userId': userId,
        'title': title,
        'message': message,
        'type': type,
        'createdAt': createdAt.toIso8601String(),
        'isRead': isRead,
        'bookingId': bookingId,
      };

  static AppNotification? fromJson(Map<String, dynamic> json) {
    final id = json['id'];
    final userId = json['userId'];
    if (id is! String || userId is! String) return null;
    return AppNotification(
      id: id,
      userId: userId,
      title: json['title'] as String? ?? '',
      message: json['message'] as String? ?? '',
      type: json['type'] as String? ?? 'general',
      createdAt: DateTime.tryParse(json['createdAt'] as String? ?? '') ?? DateTime.now(),
      isRead: json['isRead'] as bool? ?? false,
      bookingId: json['bookingId'] as String?,
    );
  }
}
