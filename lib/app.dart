import 'package:birrawrapped/components/groups/pending_invite_handler.dart';
import 'package:birrawrapped/providers/user_provider.dart';
import 'package:birrawrapped/screens/chooseAction_screen.dart';
import 'package:birrawrapped/screens/chooseDrink_screen.dart';
import 'package:birrawrapped/screens/forgot_password_screen.dart';
import 'package:birrawrapped/screens/groups/create_group_screen.dart';
import 'package:birrawrapped/screens/groups/create_meetup_screen.dart';
import 'package:birrawrapped/screens/groups/group_detail_screen.dart';
import 'package:birrawrapped/screens/groups/join_group_screen.dart';
import 'package:birrawrapped/screens/main_screen.dart';
import 'package:birrawrapped/screens/profile/edit_email_screen.dart';
import 'package:birrawrapped/screens/profile/edit_password_screen.dart';
import 'package:birrawrapped/screens/profile/edit_username_screen.dart';
import 'package:birrawrapped/screens/sendIdea_screen.dart';
import 'package:birrawrapped/screens/splash_screen.dart';
import 'package:birrawrapped/screens/verify_email_screen.dart';
import 'package:birrawrapped/screens/waitToStart_screen.dart';
import 'package:birrawrapped/screens/wrapped/global/wrapped_screen.dart';
import 'package:birrawrapped/screens/wrapped/monthly/monthly_wrapped_screen.dart';
import 'package:birrawrapped/services/notificaction_router.dart';
import 'package:birrawrapped/services/notification_service.dart';
import 'package:firebase_messaging/firebase_messaging.dart';
import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'screens/login_screen.dart';
import 'screens/register_screen.dart';
import 'screens/chooseDay_screen.dart';
import 'package:flutter_localizations/flutter_localizations.dart';
import 'package:app_links/app_links.dart';

class MyApp extends StatefulWidget {
  @override
  State<MyApp> createState() => _MyAppState();
}

class _MyAppState extends State<MyApp> {
  final _appLinks = AppLinks();
  final _navigatorKey = GlobalKey<NavigatorState>();

  @override
  void initState() {
    super.initState();
    context.read<UserProvider>().onSessionExpired = _handleSessionExpired;
    _initDeepLinks();
    _initNotificationTokenListener();
    _initNotificationTapHandling();
  }

  void _handleSessionExpired() {
    final navigator = _navigatorKey.currentState;
    if (navigator == null) return;

    navigator.pushNamedAndRemoveUntil('/login', (route) => false);
    ScaffoldMessenger.of(navigator.context).showSnackBar(
      const SnackBar(
        content: Text('La sessió ha caducat. Torna a iniciar sessió.'),
      ),
    );
  }

  void _initNotificationTapHandling() {
    FirebaseMessaging.onMessageOpenedApp.listen((message) {
      _handleNotificationTap(message);
    });
  }

  void _handleNotificationTap(RemoteMessage message) {
    final destination = NotificationRouter.resolve(message);
    if (destination != null) {
      _navigatorKey.currentState?.pushNamed(
        destination.route,
        arguments: destination.arguments,
      );
    }
  }

  void _initNotificationTokenListener() {
    FirebaseMessaging.instance.onTokenRefresh.listen((newToken) {
      final userProvider = context.read<UserProvider>();
      final userId = userProvider.getUserId();
      if (userId != null) {
        NotificactionService().addUserDeviceToken(userId, newToken);
      }
    });
  }

  void _initDeepLinks() {
    // Inclou tant el link que ha obert l'app com els que arriben després
    _appLinks.uriLinkStream.listen((uri) => _handleLink(uri));
  }

  void _handleLink(Uri uri) {
    if (uri.path == '/join') {
      final code = uri.queryParameters['code'];
      if (code == null) return;

      // L'obre PendingInviteHandler: de seguida si l'usuari ja és a dins, o
      // quan acabi el splash i el login si encara no hi és
      context.read<UserProvider>().setPendingGroupCode(code);
    }
  }

  @override
  Widget build(BuildContext context) {
    context.read<UserProvider>().loadSession();
    return MaterialApp(
      debugShowCheckedModeBanner: false,
      navigatorKey: _navigatorKey,
      title: 'Birra Wrapped',
      theme: ThemeData(
        primarySwatch: Colors.red,
      ),
      initialRoute: '/',
      routes: {
        '/': (context) => const SplashScreen(),
        '/login': (context) => const LoginScreen(),
        '/register': (context) => const RegisterScreen(),
        '/validateEmail': (context) => const VerifyEmailScreen(),
        '/chooseDay': (context) => const ChooseDayScreen(),
        '/waittostart': (context) =>
            const PendingInviteHandler(child: WaittostartScreen()),
        '/chooseAction': (context) => const ChooseActionScreen(),
        '/chooseDrink': (context) => const ChooseDrinkScreen(),
        '/home': (context) => const PendingInviteHandler(child: MainScreen()),
        '/createGroup': (context) => const CreateGroupScreen(),
        '/joinGroup': (context) => const JoinGroupScreen(),
        '/groupDetail': (context) => const GroupDetailScreen(),
        '/createMeetup': (context) => const CreateMeetupScreen(),
        '/editUsername': (context) => const EditUsernameScreen(),
        '/editEmail': (context) => const EditEmailScreen(),
        '/editPassword': (context) => const EditPasswordScreen(),
        '/forgotPassword': (context) => const ForgotPasswordScreen(),
        '/wrapped': (context) => const WrappedScreen(),
        '/monthlyWrapped': (context) => const MonthlyWrappedScreen(),
        '/sendIdea': (context) => const sendIdeaScreen(),
      },
      localizationsDelegates: const [
        GlobalMaterialLocalizations.delegate,
        GlobalWidgetsLocalizations.delegate,
        GlobalCupertinoLocalizations
            .delegate, // Es buena práctica incluirlo si usas iOS
      ],
      supportedLocales: const [
        Locale('ca', ''), // Català
        //Locale('en', ''), // Anglès
      ],
    );
  }
}
