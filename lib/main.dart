import 'package:flutter/material.dart';
import 'screens/cuaca_screen.dart';
import 'screens/home_screen.dart';
import 'screens/info_screen.dart';
import 'screens/lokasi_screen.dart';
import 'screens/notifikasi_screen.dart';
import 'screens/statistik_screen.dart';
import 'services/notification_service.dart';

Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized();
  await NotificationService.instance.init();
  runApp(const KalimantanAirFireApp());
}

class KalimantanAirFireApp extends StatelessWidget {
  const KalimantanAirFireApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'Kalimantan Air & Fire Monitor',
      debugShowCheckedModeBanner: false,
      theme: ThemeData(
        colorScheme: ColorScheme.fromSeed(
          seedColor: const Color(0xFF1A237E),
          brightness: Brightness.light,
        ),
        useMaterial3: true,
        appBarTheme: const AppBarTheme(
          centerTitle: true,
        ),
      ),
      // Named Route: pengganti properti "home"
      initialRoute: '/',
      routes: {
        '/': (context) => const HomeScreen(),
        '/statistik': (context) => const StatistikScreen(),
        '/lokasi': (context) => const LokasiScreen(),
        '/info': (context) => const InfoScreen(),
        '/notifikasi': (context) => const NotifikasiScreen(),
        '/cuaca': (context) => const CuacaScreen(),
      },
    );
  }
}
