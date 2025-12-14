import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_localizations/flutter_localizations.dart';
import 'package:intl/date_symbol_data_local.dart';
import 'package:provider/provider.dart';
import 'database/database_helper.dart';
import 'screens/home_screen.dart';
import 'providers/machines_provider.dart';
import 'providers/daily_stats_provider.dart';
import 'config/app_theme.dart';

void main() async {
  WidgetsFlutterBinding.ensureInitialized();
  
  // Hide status bar but use its space

  SystemChrome.setEnabledSystemUIMode(SystemUiMode.edgeToEdge);
  
  await initializeDateFormatting('ar', null);
  
  await DatabaseHelper.instance.database;
  
  runApp(const MachineryApp());
}

class MachineryApp extends StatelessWidget {
  const MachineryApp({Key? key}) : super(key: key);

  @override
  Widget build(BuildContext context) {
    return MultiProvider(
      providers: [
        ChangeNotifierProvider(create: (_) => MachinesProvider()),
        ChangeNotifierProvider(create: (_) => DailyStatsProvider()),
      ],
      child: MaterialApp(
        title: 'إدارة المعدات',
        debugShowCheckedModeBanner: false,
        theme: AppTheme.lightTheme,
        locale: const Locale('ar'),
        supportedLocales: const [
          Locale('ar'),
        ],
        localizationsDelegates: const [
          GlobalMaterialLocalizations.delegate,
          GlobalWidgetsLocalizations.delegate,
          GlobalCupertinoLocalizations.delegate,
        ],
        home: Directionality(
          textDirection: TextDirection.rtl,
          child: HomeScreen(),
        ),
      ),
    );
  }
}
