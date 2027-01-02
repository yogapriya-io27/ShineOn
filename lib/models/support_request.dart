class SupportRequest {
  const SupportRequest({
    required this.id,
    required this.userId,
    required this.type,
    required this.subject,
    required this.message,
    required this.createdAt,
    this.status = 'Open',
    this.contactEmail = '',
    this.contactPhone = '',
  });

  final String id;
  final String userId;
  final String type; // Complaint, Question, Feedback
  final String subject;
  final String message;
  final DateTime createdAt;
  final String status;
  final String contactEmail;
  final String contactPhone;

  Map<String, dynamic> toJson() => {
        'id': id,
        'userId': userId,
        'type': type,
        'subject': subject,
        'message': message,
        'createdAt': createdAt.toIso8601String(),
        'status': status,
        'contactEmail': contactEmail,
        'contactPhone': contactPhone,
      };

  static SupportRequest? fromJson(Map<String, dynamic> json) {
    final id = json['id'];
    final userId = json['userId'];
    if (id is! String || userId is! String) return null;
    return SupportRequest(
      id: id,
      userId: userId,
      type: json['type'] as String? ?? 'Question',
      subject: json['subject'] as String? ?? '',
      message: json['message'] as String? ?? '',
      createdAt: DateTime.tryParse(json['createdAt'] as String? ?? '') ?? DateTime.now(),
      status: json['status'] as String? ?? 'Open',
      contactEmail: json['contactEmail'] as String? ?? '',
      contactPhone: json['contactPhone'] as String? ?? '',
    );
  }
}
