import 'package:flutter/material.dart';
import 'app_colors.dart';
import 'screens/login_screen.dart';

void main() => runApp(FlutterChatApp());

class FlutterChatApp extends StatelessWidget {
  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'Flutter Chat Dashboard',
      theme: ThemeData(
        brightness: Brightness.light,
        primaryColor: AppColors.primary,
        colorScheme:
        ColorScheme.fromSwatch().copyWith(secondary: AppColors.accent),
        scaffoldBackgroundColor: AppColors.bg,
        visualDensity: VisualDensity.adaptivePlatformDensity,
      ),
      home: LoginScreen(),
      debugShowCheckedModeBanner: false,
    );
  }
}
