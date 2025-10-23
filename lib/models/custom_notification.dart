class CustomNotification {
  final String id;
  final String message;
  final String date;
  bool isSeen;

  CustomNotification({
    required this.id,
    required this.message,
    required this.date,
    this.isSeen = false,
  });
}