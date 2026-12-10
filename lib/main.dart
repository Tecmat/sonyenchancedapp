import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'providers/camera_provider.dart';
import 'screens/connect_screen.dart';
import 'theme/app_theme.dart';

void main() {
  runApp(const SonyEnhancedApp());
}

class SonyEnhancedApp extends StatelessWidget {
  const SonyEnhancedApp({super.key});

  @override
  Widget build(BuildContext context) {
    return ChangeNotifierProvider(
      create: (_) => CameraProvider(),
      child: MaterialApp(
        title: 'Sony Enhanced App',
        debugShowCheckedModeBanner: false,
        theme: AppTheme.dark(),
        home: const ConnectScreen(),
      ),
    );
  }
}
