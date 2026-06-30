import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import 'core/cache/cache_data.dart';
import 'core/cache/cache_helper.dart';
import 'core/cache/cache_keys.dart';
import 'core/helper/app_router.dart';
import 'core/network/api_helper.dart';

Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized();
  await CacheHelper.init();
  CacheData.accessToken = CacheHelper.getData(key: CacheKeys.accessToken) as String?;
  CacheData.userId = CacheHelper.getData(key: CacheKeys.userId) as String?;
  CacheData.userName = CacheHelper.getData(key: CacheKeys.userName) as String?;

  // If the access token can't be refreshed (e.g. expired refresh token),
  // ApiHelper clears the session and calls this so we can kick the user
  // back to the login screen from anywhere in the app.
  ApiHelper.onSessionExpired = () {
    AppRouter.router.go(AppRouter.kLogin);
  };

  runApp(const MyApp());
}

class MyApp extends StatelessWidget {
  const MyApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp.router(
      debugShowCheckedModeBanner: false,
      title: 'Task Manager',
      routerConfig: AppRouter.router,
    );
  }
}
