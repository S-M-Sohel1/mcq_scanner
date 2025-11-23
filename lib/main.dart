import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'theme.dart';
import 'screens/auth/provider/auth_provider.dart';
import 'screens/scanner/provider/scanner_provider.dart';
import 'screens/history/provider/history_provider.dart';
import 'screens/profile/provider/profile_provider.dart';
import 'screens/auth/view/login_view.dart';

void main() {
  runApp(const MCQScannerApp());
}

class MCQScannerApp extends StatelessWidget {
  const MCQScannerApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MultiProvider(
      providers: [
        ChangeNotifierProvider(create: (_) => AuthProvider()),
        ChangeNotifierProvider(create: (_) => ScannerProvider()),
        ChangeNotifierProvider(create: (_) => HistoryProvider()),
        ChangeNotifierProvider(create: (_) => ProfileProvider()),
      ],
      child: MaterialApp(
        title: 'MCQ Scanner',
        theme: AppTheme.lightTheme,
        home: const LoginView(),
        debugShowCheckedModeBanner: false,
      ),
    );
  }
}
