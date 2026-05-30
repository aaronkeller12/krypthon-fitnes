import 'package:flutter/material.dart';
import 'package:firebase_core/firebase_core.dart';
import 'package:firebase_messaging/firebase_messaging.dart';
import 'package:provider/provider.dart';
import 'core/app_provider.dart';
import 'core/app_router.dart';
import 'theme/app_theme.dart';
import 'firebase_options.dart';
import 'services/notification_service.dart';

void main() async {
  WidgetsFlutterBinding.ensureInitialized();

  await Firebase.initializeApp(
    options: DefaultFirebaseOptions.currentPlatform,
  );

  // Register background message handler before runApp
  FirebaseMessaging.onBackgroundMessage(firebaseMessagingBackgroundHandler);

  // Init local notifications + FCM foreground listener
  await NotificationService.instance.init();

  runApp(const KrypthonApp());
}

class KrypthonApp extends StatelessWidget {
  const KrypthonApp({super.key});

  @override
  Widget build(BuildContext context) {
    return ChangeNotifierProvider(
      create: (_) => AppProvider(),
      child: Builder(
        builder: (context) {
          final provider = context.watch<AppProvider>();

          // Save FCM token when user logs in
          if (provider.status == AuthStatus.authenticated &&
              provider.user != null) {
            NotificationService.instance
                .saveTokenForUser(provider.user!.uid);
          }

          return MaterialApp.router(
            title: 'KRYPTHON FITNESS',
            debugShowCheckedModeBanner: false,
            theme: AppTheme.dark,
            routerConfig: AppRouter.router(provider),
          );
        },
      ),
    );
  }
}
