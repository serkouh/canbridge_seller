import 'package:canbridge_seller/src/core/color_constants.dart';
import 'package:canbridge_seller/src/presentation/screens/routes/bottomnavbar.dart';
import 'package:canbridge_seller/src/presentation/screens/signup_flow/widgets/signup.dart';
import 'package:firebase_messaging/firebase_messaging.dart';
import 'package:fluttertoast/fluttertoast.dart';
import 'package:get_it/get_it.dart';
import 'package:shared_preferences/shared_preferences.dart';

import '../src/core/constants.dart';
import '../src/dependency_injection/dependency_injection.dart';
import '../src/presentation/screens/chat/chat.dart';
import '../src/presentation/screens/chat_contacts/chat_contacts.dart';
import '../src/presentation/screens/confirm_order/confirm_order.dart';
import '../src/presentation/screens/create_gig/create_gig.dart';
import '../src/presentation/screens/home/home.dart';
import '../src/presentation/screens/login/login.dart';
import '../src/presentation/screens/order_details/order_details.dart';
import '../src/presentation/screens/order_history/order_history.dart';
import '../src/presentation/screens/profile/profile.dart';
import '../src/presentation/screens/proof_for_milestone/proof_for_milestone.dart';
import '../src/presentation/screens/service_details/service_details.dart';
import '../src/presentation/screens/signup_flow/signup_flow.dart';
import '../src/presentation/screens/splash/splash.dart';
import '../src/presentation/screens/statistics/statistics.dart';
import '../src/presentation/screens/urgent_order/urgent_order.dart';
import '../src/presentation/screens/work_calender/work_calender.dart';
import '../src/routes/custom_page_route.dart';
import 'package:firebase_core/firebase_core.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'firebase_options.dart';
import 'package:firebase_crashlytics/firebase_crashlytics.dart';

Constants constants = Constants();

final GlobalKey<NavigatorState> navigatorKey = GlobalKey<NavigatorState>();
Future<void> _firebaseMessagingBackgroundHandler(RemoteMessage message) async {
  print("Background notification received: ${message.notification?.title}");
}

final getIt = GetIt.instance;

void setup() {
  getIt.registerLazySingleton<PasswordStrengthService>(
      () => PasswordStrengthService());
}

Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized();
  await Firebase.initializeApp(
    options: DefaultFirebaseOptions.currentPlatform,
  );
  setupDependencyInjection();
  SystemChrome.setPreferredOrientations([DeviceOrientation.portraitUp]);

  // Request notification permissions (for iOS)
  FirebaseMessaging messaging = FirebaseMessaging.instance;
  NotificationSettings settings = await messaging.requestPermission(
    alert: true,
    badge: true,
    sound: true,
  );

  if (settings.authorizationStatus == AuthorizationStatus.authorized) {
    print('User granted permission for notifications');
  } else {
    print('User denied notification permissions');
  }

  // Lock orientation to portrait

  // Initialize shared preferences

  // Listen for foreground notifications
  FirebaseMessaging.onMessage.listen((RemoteMessage message) {
    print("Foreground notification received: ${message.notification?.title}");

    Fluttertoast.showToast(
      msg: message.notification?.title ?? "New Notification",
      toastLength: Toast.LENGTH_LONG,
      gravity: ToastGravity.TOP,
      backgroundColor: Colors.black87,
      textColor: Colors.white,
      fontSize: 16.0,
    );
  });

  // Handle background notifications when the app is opened from a notification
  FirebaseMessaging.onMessageOpenedApp.listen((RemoteMessage message) {
    print("Notification opened: ${message.notification?.title}");
  });

  // Set the background message handler
  FirebaseMessaging.onBackgroundMessage(_firebaseMessagingBackgroundHandler);
  // FirebaseCrashlytics.instance.crash();
  setup();
  runApp(const ProviderScope(child: MyApp()));
}

class MyApp extends StatelessWidget {
  const MyApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'Canbridge',
      navigatorKey: navigatorKey,
      debugShowCheckedModeBanner: false,
      initialRoute: "/",
      onGenerateRoute: (settings) {
        switch (settings.name) {
          case '/':
            return CustomPageRoute(child: const SplashScreen());
          case LoginScreen.routeName:
            return CustomPageRoute(child: LoginScreen());
          case SignUpFlowScreen.routeName:
            return CustomPageRoute(child: SignUpFlowScreen());
          case HomeScreen.routeName:
            return CustomPageRoute(child: HomeScreen());
          case ProfileScreen.routeName:
            return CustomPageRoute(child: ProfileScreen());
          case BottomNavWrapper.routeName:
            return CustomPageRoute(child: BottomNavWrapper());
          case ChatScreen.routeName:
            return CustomPageRoute(child: ChatScreen());
          case ChatContactsScreen.routeName:
            return CustomPageRoute(child: ChatContactsScreen());
          case CreateGigScreen.routeName:
            return CustomPageRoute(
              child: CreateGigScreen(
                updategigs: () {},
                maindata: null,
              ),
              settings: settings.arguments,
            );
          case OrderHistoryScreen.routeName:
            return CustomPageRoute(
              child: const OrderHistoryScreen(),
              settings: settings.arguments,
            );
          case OrdersDetailsScreen.routeName:
            return CustomPageRoute(
              child: OrdersDetailsScreen(),
              settings: settings.arguments,
            );
          case UrgentOrderScreen.routeName:
            return CustomPageRoute(child: UrgentOrderScreen());

          case StatisticsScreen.routeName:
            return CustomPageRoute(child: StatisticsScreen());

          case ServiceDetailsScreen.routeName:
            return CustomPageRoute(
              child: const ServiceDetailsScreen(),
              settings: settings.arguments,
            );
          case WorkCalenderScreen.routeName:
            return CustomPageRoute(child: WorkCalenderScreen());
          default:
            return null;
        }
      },
      theme: ThemeData(
        useMaterial3: false, // Disable Material 3 to revert to Material 2
        colorScheme: ColorScheme.light(
          primary: ColorConstants().primaryColor, // Header background color
          onPrimary: Colors.white, // Header text color
          onSurface: Colors.black, // Body text color
        ),
        dialogBackgroundColor: Colors.white,
      ),
      builder: (context, child) {
        return Overlay(
          initialEntries: [
            OverlayEntry(builder: (context) => child!),
          ],
        );
      },
    );
  }
}
