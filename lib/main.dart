import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:firebase_core/firebase_core.dart';
import 'package:flutter_dotenv/flutter_dotenv.dart';
import 'package:firebase_messaging/firebase_messaging.dart';
import 'core/services/notification_service.dart';
import 'app.dart';
import 'firebase_options.dart';

Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized(); // ✅ required

  // ✅ Load .env
  await dotenv.load(fileName: ".env");

  try {
    // ✅ Initialize Firebase
    await Firebase.initializeApp(
      options: DefaultFirebaseOptions.currentPlatform,
    );
    
    // ✅ Setup Background Messaging
    FirebaseMessaging.onBackgroundMessage(firebaseMessagingBackgroundHandler);

    // ✅ Initialize Local Notifications & FCM
    await NotificationService().initialize();
    
  } catch (e) {
    debugPrint('Firebase initialization warning: $e');
  }

  // ✅ Run App
  runApp(
    const ProviderScope(
      child: UrbanServeApp(),
    ),
  );
}