class ReminderModel {
  final int reminderId;
  final String message;
  final bool isRead;
  final String? dateSent;

  ReminderModel({
    required this.reminderId,
    required this.message,
    required this.isRead,
    this.dateSent,
  });

  factory ReminderModel.fromJson(Map<String, dynamic> json) {
    return ReminderModel(
      reminderId: json['reminder_id'] ?? 0,
      message: json['message'] ?? '',
      isRead: json['is_read'] ?? false,
      dateSent: json['date_sent']?.toString(),
    );
  }
}
