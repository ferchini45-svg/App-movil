// lib/main.dart
import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'providers/auth_provider.dart';
import 'screens/login_screen.dart';
import 'screens/home_screen.dart';

void main() {
  runApp(
    MultiProvider(
      providers: [
        ChangeNotifierProvider(create: (_) => AuthProvider()),
      ],
      child: MyApp(),
    ),
  );
}

class MyApp extends StatelessWidget {
  @override
  Widget build(BuildContext context) {
    return Consumer<AuthProvider>(
      builder: (context, auth, child) {
        return MaterialApp(
          title: 'FAS CREW Academy',
          debugShowCheckedModeBanner: false,
          // Aquí aplicamos el tema oscuro o claro en toda la app
          theme: auth.isDarkMode ? ThemeData.dark() : ThemeData.light(),
          // Lógica de ruteo inicial
          home: auth.token == null ? LoginScreen() : HomeScreen(),
        );
      },
    );
  }
}