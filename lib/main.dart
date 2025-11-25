import 'package:aspire_tech/core/bloc_observer/my_bloc_observer.dart';
import 'package:aspire_tech/core/helper/dio/dio_helper.dart';
import 'package:aspire_tech/core/helper/notification_services/firebase_api.dart';
import 'package:aspire_tech/core/helper/notification_services/notification_services.dart';
import 'package:aspire_tech/core/helper/secure_storage/cached/cached_keys.dart';
import 'package:aspire_tech/core/helper/secure_storage/cached/cached_variables.dart';
import 'package:aspire_tech/core/helper/secure_storage/secure_storage.dart';
import 'package:aspire_tech/core/utils/app_root/app_root.dart';

import 'package:aspire_tech/firebase_options.dart';
import 'package:easy_localization/easy_localization.dart';
import 'package:firebase_core/firebase_core.dart';
import 'package:firebase_messaging/firebase_messaging.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_phoenix/flutter_phoenix.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:internet_connection_checker/internet_connection_checker.dart';

void main() async {
  WidgetsFlutterBinding.ensureInitialized();
  SystemChrome.setPreferredOrientations(
    [
      DeviceOrientation.portraitUp,
      DeviceOrientation.portraitDown,
    ],
  );

  Future.wait([
    EasyLocalization.ensureInitialized(),
    SecureStorage.init(),
    DioHelper.init(),
    ScreenUtil.ensureScreenSize(),
  ]);

  Bloc.observer = MyBlocObserver();
  CachedVariables.token = await SecureStorage.getData(key: CachedKeys.token);
  CachedVariables.onBoarding =
      await SecureStorage.getData(key: CachedKeys.onBoarding);
  // CachedVariables.hotline =
  //     await SecureStorage.getData(key: CachedKeys.hotline);

  await Firebase.initializeApp(
      options: DefaultFirebaseOptions.currentPlatform, name: "istanha");
  await FirebaseApi().initNotification();
  FirebaseMessaging.onMessage.listen((message) {
    debugPrint(
        '==================== FOREGROUND NOTIFICATION ======================');
    NotificationService().initNotification();
    NotificationService().showNotification(
        title: '${message.notification!.title}',
        body: "${message.notification!.body}");
    debugPrint('Notification title: ${message.notification!.title}');
    debugPrint('Notification body: ${message.notification!.body}');
  });

  bool? isConnected;
  var connectivity = InternetConnectionChecker.instance;
  await connectivity.hasConnection.then((value) => isConnected = value);
  debugPrint("The internet connection is: $isConnected");

  runApp(
    EasyLocalization(
      supportedLocales: const [
        Locale('ar', ""),
        // Locale('en', ""),
      ],
      path: 'assets/lang',
      saveLocale: true,
      fallbackLocale: const Locale('ar'),
      useOnlyLangCode: true,
      child: Phoenix(
        child: AppRoot(isConnected: isConnected ?? false),
      ),
    ),
  );
}
