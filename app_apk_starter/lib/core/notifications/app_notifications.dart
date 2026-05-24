import 'package:flutter_local_notifications/flutter_local_notifications.dart';

class AppNotifications {
  AppNotifications._();

  static final AppNotifications instance = AppNotifications._();

  final FlutterLocalNotificationsPlugin _plugin = FlutterLocalNotificationsPlugin();
  bool _ready = false;
  int _id = 0;

  static const _channelId = 'fast_order_updates';
  static const _channelName = 'Order updates';

  Future<void> init() async {
    const android = AndroidInitializationSettings('@mipmap/ic_launcher');
    const ios = DarwinInitializationSettings();
    const settings = InitializationSettings(android: android, iOS: ios);
    await _plugin.initialize(settings);

    final androidPlugin =
        _plugin.resolvePlatformSpecificImplementation<AndroidFlutterLocalNotificationsPlugin>();
    await androidPlugin?.requestNotificationsPermission();

    const channel = AndroidNotificationChannel(
      _channelId,
      _channelName,
      description: 'Alerts when orders are placed and bills are paid',
      importance: Importance.high,
    );
    await androidPlugin?.createNotificationChannel(channel);
    _ready = true;
  }

  Future<void> showOrderPlaced({
    required int tableNumber,
    required int orderNumber,
    required int itemCount,
  }) async {
    await _show(
      title: 'Order placed',
      body: 'Table $tableNumber · Order #$orderNumber · $itemCount items sent to kitchen',
    );
  }

  Future<void> showBillPaid({
    required int tableNumber,
    required int orderNumber,
    required int total,
  }) async {
    await _show(
      title: 'Bill paid',
      body: 'Table $tableNumber · Order #$orderNumber · ₹$total received',
    );
  }

  Future<void> _show({required String title, required String body}) async {
    if (!_ready) return;

    await _plugin.show(
      ++_id,
      title,
      body,
      const NotificationDetails(
        android: AndroidNotificationDetails(
          _channelId,
          _channelName,
          importance: Importance.high,
          priority: Priority.high,
          icon: '@mipmap/ic_launcher',
        ),
        iOS: DarwinNotificationDetails(),
      ),
    );
  }
}
