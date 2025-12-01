import 'package:aspire_tech/core/helper/secure_storage/cached/cached_keys.dart';
import 'package:aspire_tech/core/helper/secure_storage/secure_storage.dart';
import 'package:firebase_messaging/firebase_messaging.dart';
import 'package:flutter/material.dart';

class FirebaseApi {
  final _firebaseMessaging = FirebaseMessaging.instance;

  // late final fcmToken;
  Future<void> initNotification() async {
    // تم إزالة طلب إذن الإشعارات
    // await _firebaseMessaging.requestPermission();

    await _firebaseMessaging.setForegroundNotificationPresentationOptions(
      alert: true,
      badge: true,
      sound: true,
    );

    await _firebaseMessaging.getToken().then((value) async {
      await SecureStorage.saveData(key: CachedKeys.fcmToken, value: value!);
      debugPrint(
          "fcmToken: ${await SecureStorage.getData(key: CachedKeys.fcmToken)}");
    }).catchError((error) {
      debugPrint("eeeeeeeeeeee ${error.toString()}");
    });
  }
}
