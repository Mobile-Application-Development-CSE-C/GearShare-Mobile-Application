import 'package:material_ui/material_ui.dart';
import 'data/sample_tools.dart';
import 'screens/dashboard_screen.dart';
import 'screens/landing_screen.dart';
import 'screens/nearby_tools_screen.dart';
import 'screens/my_rentals_screen.dart';
import 'screens/notification_history_screen.dart';
import 'screens/tool_details_screen.dart';
import 'services/notification_manager.dart';
import 'theme/app_theme.dart';

final GlobalKey<NavigatorState> appNavigatorKey = GlobalKey<NavigatorState>();

Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized();

  NotificationManager.instance.onNotificationTap = (payload) {
    final navigator = appNavigatorKey.currentState;
    if (navigator == null) return;

    final parts = payload.split(':');
    final type = parts.isNotEmpty ? parts.first : '';
    final relatedId = parts.length > 1 ? parts.sublist(1).join(':') : '';

    if (type == 'booking_confirmation' ||
        type == 'booking_success' ||
        type == 'rental_reminder' ||
        type == 'return_reminder') {
      navigator.push(
        MaterialPageRoute(builder: (_) => const MyRentalsScreen()),
      );
      return;
    }

    if (type == 'tool_availability') {
      final tool = sampleTools.firstWhere(
        (t) => t.id == relatedId,
        orElse: () => sampleTools.first,
      );
      navigator.push(
        MaterialPageRoute(builder: (_) => ToolDetailsScreen(tool: tool)),
      );
      return;
    }

    navigator.push(
      MaterialPageRoute(builder: (_) => const NotificationHistoryScreen()),
    );
  };

  await NotificationManager.instance.init();
  runApp(const GearShareApp());
}

class GearShareApp extends StatelessWidget {
  const GearShareApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      navigatorKey: appNavigatorKey,
      title: 'GearShare - EXP 6: GPS Location Information',
      debugShowCheckedModeBanner: false,
      theme: AppTheme.lightTheme,
      home: const NearbyToolsScreen(),
      routes: {
        '/landing': (_) => const LandingScreen(),
        '/dashboard': (_) => const DashboardScreen(),
      },
    );
  }
}
