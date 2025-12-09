/// Represents a user notification in the application.
///
/// Notifications are stored in Firestore and displayed in the notification center.
class AppNotification {
  /// Unique identifier of the notification.
  final String id;

  /// Title of the notification.
  final String title;

  /// Body message of the notification.
  final String message;

  /// Time when the notification was created.
  final DateTime timestamp;

  /// Whether the notification has been read by the user.
  final bool isRead;

  AppNotification({
    required this.id,
    required this.title,
    required this.message,
    required this.timestamp,
    required this.isRead,
  });

  /// Creates an [AppNotification] instance from a Firestore document.
  ///
  /// [id] is the document ID.
  /// [map] contains the document data.
  factory AppNotification.fromMap(String id, Map<String, dynamic> map) {
    return AppNotification(
      id: id,
      title: map['title'] ?? '',
      message: map['message'] ?? '',
      timestamp: map['timestamp'] != null
          ? (map['timestamp'] as dynamic).toDate()
          : DateTime.now(),
      isRead: map['isRead'] ?? false,
    );
  }
}
