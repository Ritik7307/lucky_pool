import 'package:flutter/material.dart';
import 'package:hive_flutter/hive_flutter.dart';
import 'package:provider/provider.dart';

import 'models/pool_model.dart';
import 'models/member_model.dart';
import 'models/payment_model.dart';
import 'models/winner_history_model.dart';
import 'providers/pool_provider.dart';
import 'theme/app_theme.dart';
import 'screens/splash_screen.dart';

void main() async {
  WidgetsFlutterBinding.ensureInitialized();
  
  await Hive.initFlutter();
  
  Hive.registerAdapter(PoolModelAdapter());
  Hive.registerAdapter(MemberModelAdapter());
  Hive.registerAdapter(PaymentModelAdapter());
  Hive.registerAdapter(WinnerHistoryModelAdapter());
  
  final poolProvider = PoolProvider();
  await poolProvider.init();

  runApp(
    MultiProvider(
      providers: [
        ChangeNotifierProvider.value(value: poolProvider),
      ],
      child: const LuckyPoolApp(),
    ),
  );
}

class LuckyPoolApp extends StatelessWidget {
  const LuckyPoolApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'Lucky Pool',
      debugShowCheckedModeBanner: false,
      theme: AppTheme.lightTheme,
      home: const SplashScreen(),
    );
  }
}
