import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import 'core/models/user_profile.dart';
import 'core/theme/app_theme.dart';
import 'data/local/database_service.dart';
import 'providers/theme_provider.dart';
import 'ui/screens/create_reminder_screen.dart';
import 'ui/screens/login_screen.dart';
import 'ui/screens/alarm_screen.dart';
import 'providers/reminder_provider.dart';
import 'services/notification_service.dart';

class GeoReminderApp extends StatelessWidget {
  const GeoReminderApp({super.key});

  static final GlobalKey<NavigatorState> navigatorKey =
      GlobalKey<NavigatorState>();

  @override
  Widget build(BuildContext context) {
    final themeProvider = context.watch<ThemeProvider>();
    return MaterialApp(
      title: 'GeoReminder',
      debugShowCheckedModeBanner: false,
      theme: AppTheme.lightTheme,
      darkTheme: AppTheme.darkTheme,
      themeMode: themeProvider.themeMode,
      navigatorKey: navigatorKey,
      home: const _AuthGate(),
    );
  }
}

class _AuthGate extends StatefulWidget {
  const _AuthGate();

  @override
  State<_AuthGate> createState() => _AuthGateState();
}

class _AuthGateState extends State<_AuthGate> {
  late Future<UserProfile?> _userFuture;

  @override
  void initState() {
    super.initState();
    _userFuture = DatabaseService.instance.getUser();
    NotificationService.instance.initialize(onTap: _handleNotificationTap);
  }

  Future<void> _handleNotificationTap(String? payload) async {
    final alert = PendingAlert.fromPayload(payload);
    if (alert == null) return;
    final nav = GeoReminderApp.navigatorKey.currentState;
    if (nav == null) return;
    nav.push(
      MaterialPageRoute(
        fullscreenDialog: true,
        builder: (_) => AlarmScreen(
          args: AlarmScreenArgs(
            title: alert.title,
            message: alert.message,
            createdAtIso: alert.createdAtIso,
            distanceMeters: alert.distanceMeters,
            radiusMeters: alert.radiusMeters,
          ),
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return FutureBuilder<UserProfile?>(
      future: _userFuture,
      builder: (context, snapshot) {
        if (snapshot.connectionState != ConnectionState.done) {
          return const Scaffold(
            body: Center(child: CircularProgressIndicator()),
          );
        }
        if (snapshot.data != null) {
          return const CreateReminderScreen();
        }
        return LoginScreen(
          onLoginSuccess: () {
            setState(() {
              _userFuture = DatabaseService.instance.getUser();
            });
          },
        );
      },
    );
  }
}
