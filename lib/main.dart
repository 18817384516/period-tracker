import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:period_tracker/services/storage.dart';
import 'package:period_tracker/screens/home_screen.dart';

void main() async {
  WidgetsFlutterBinding.ensureInitialized();
  SystemChrome.setPreferredOrientations([DeviceOrientation.portraitUp]);
  await StorageService.instance.init();
  runApp(const PeriodTrackerApp());
}

class PeriodTrackerApp extends StatelessWidget {
  const PeriodTrackerApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: '经期助手',
      debugShowCheckedModeBanner: false,
      theme: ThemeData(
        colorScheme: ColorScheme.fromSeed(
          seedColor: const Color(0xFFE86B8C),
          brightness: Brightness.light,
        ),
        useMaterial3: true,
        fontFamily: null,
      ),
      home: const HomeScreen(),
    );
  }
}
