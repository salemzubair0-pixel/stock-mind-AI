import 'package:flutter/gestures.dart';
import 'package:flutter/material.dart';
import 'package:flutter_localizations/flutter_localizations.dart';
import 'core/theme/app_theme.dart';
import 'features/file_import/screens/file_import_screen.dart';

void main() {
  WidgetsFlutterBinding.ensureInitialized();
  runApp(const StockMindApp());
}

class StockMindApp extends StatelessWidget {
  final bool checkBackendOnStart;

  const StockMindApp({super.key, this.checkBackendOnStart = true});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'StockMind AI - منصة ذكاء الأعمال والتحليلات المالية',
      debugShowCheckedModeBanner: false,
      theme: AppTheme.lightTheme,
      scrollBehavior: const MaterialScrollBehavior().copyWith(
        dragDevices: {
          PointerDeviceKind.touch,
          PointerDeviceKind.mouse,
          PointerDeviceKind.trackpad,
          PointerDeviceKind.stylus,
        },
      ),
      locale: const Locale('ar'),
      supportedLocales: const [
        Locale('ar'),
        Locale('en'),
      ],
      localizationsDelegates: const [
        GlobalMaterialLocalizations.delegate,
        GlobalWidgetsLocalizations.delegate,
        GlobalCupertinoLocalizations.delegate,
      ],
      home: FileImportScreen(checkBackendOnStart: checkBackendOnStart),
    );
  }
}
