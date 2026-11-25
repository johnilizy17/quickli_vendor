import 'dart:async';
import 'package:firebase_core/firebase_core.dart';
import 'package:firebase_messaging/firebase_messaging.dart';
import 'package:get/get.dart';
import 'package:get_storage/get_storage.dart';
import '../../firebase_options.dart';
import '../constants/api_route.dart';
import '../utils/app_logger.dart';
import 'api_service.dart';

@pragma('vm:entry-point')
Future<void> firebaseMessagingBackgroundHandler(RemoteMessage message) async {
  if (Firebase.apps.isEmpty) {
    await Firebase.initializeApp(options: DefaultFirebaseOptions.currentPlatform);
  }
  appLog('[FCM] Background message: ${message.messageId}');
}

class NotificationService extends GetxService {
  static NotificationService get to => Get.find();

  static const _tokenKey = 'vendor_fcm_token';
  static const _syncedTokenKey = 'vendor_fcm_token_synced';

  final ApiService _api = ApiService.to;
  final GetStorage _box = GetStorage();

  String? fcmToken;
  bool _initialized = false;
  bool _syncing = false;
  StreamSubscription<String>? _tokenRefreshSub;

  @override
  void onClose() {
    _tokenRefreshSub?.cancel();
    super.onClose();
  }

  Future<void> init() async {
    if (_initialized) return;
    _initialized = true;

    try {
      final settings = await FirebaseMessaging.instance.requestPermission(
        alert: true,
        badge: true,
        sound: true,
      );
      appLog('[FCM] Permission: ${settings.authorizationStatus}');

      _tokenRefreshSub = FirebaseMessaging.instance.onTokenRefresh.listen((token) {
        fcmToken = token;
        syncToken(force: true);
      });

      FirebaseMessaging.onMessage.listen((message) {
        appLog('[FCM] Foreground message: ${message.messageId}');
      });

      appLog('[FCM] Notification service initialized');
    } catch (e) {
      appLog('[FCM] Init failed: $e');
    }
  }

  Future<String?> syncToken({bool force = false}) async {
    await init();
    if (_syncing) return fcmToken;

    _syncing = true;
    try {
      final token = await FirebaseMessaging.instance.getToken();
      if (token == null || token.isEmpty) return null;

      fcmToken = token;
      await _box.write(_tokenKey, token);

      final accessToken = ApiService.to.accessToken;
      if (accessToken == null || accessToken.isEmpty) return token;

      final syncedToken = _box.read<String>(_syncedTokenKey);
      if (!force && syncedToken == token) return token;

      await _api.patch(
        ApiRoute.updateProfile,
        data: {'fcmToken': token},
      );
      await _box.write(_syncedTokenKey, token);
      appLog('[FCM] Token saved to backend');
      return token;
    } catch (e) {
      appLog('[FCM] Failed to save token: $e');
      return fcmToken;
    } finally {
      _syncing = false;
    }
  }
}
