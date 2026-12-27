abstract interface class NotificationGateway {
  bool get isSupported;

  Stream<String> get taps;

  Future<String?> initialize();

  Future<bool> requestPermission();

  Future<void> cancelAll();

  Future<void> scheduleWeekly({
    required int id,
    required int weekday,
    required int minutes,
    required String title,
    required String body,
    required String payload,
  });
}
