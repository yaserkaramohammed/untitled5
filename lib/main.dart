import 'package:flutter/material.dart';
import 'package:firebase_core/firebase_core.dart';
import 'package:firebase_auth/firebase_auth.dart';

import 'firebase_options.dart';
import 'login_screen.dart';
import 'home_screen.dart';
import 'notification_service.dart';

void main() async {
  WidgetsFlutterBinding.ensureInitialized();

  await Firebase.initializeApp(
    options: DefaultFirebaseOptions.currentPlatform,
  );

  // ✅ Init Local Notifications
  await NotificationService.init();

  runApp(const PSUTLostFoundApp());
}

class PSUTLostFoundApp extends StatelessWidget {
  const PSUTLostFoundApp({super.key});

  @override
  Widget build(BuildContext context) {
    // ✅ PSUT Colors
    const psutBlue = Color(0xFF003A70);
    const psutGold = Color(0xFFF4B400);
    const bg = Color(0xFFF5F6FA);

    final theme = ThemeData(
      useMaterial3: true,
      scaffoldBackgroundColor: bg,

      // ✅ Global Color Scheme
      colorScheme: ColorScheme.fromSeed(
        seedColor: psutBlue,
        primary: psutBlue,
        secondary: psutGold,
        background: bg,
      ),

      // ✅ AppBar Style
      appBarTheme: const AppBarTheme(
        backgroundColor: psutBlue,
        foregroundColor: Colors.white,
        elevation: 1,
        centerTitle: true,
        titleTextStyle: TextStyle(
          color: Colors.white,
          fontSize: 18,
          fontWeight: FontWeight.w700,
        ),
      ),

      // ✅ Card Style (FIXED)
      cardTheme: CardThemeData(
        elevation: 2,
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(16),
        ),
      ),

      // ✅ Buttons Style
      elevatedButtonTheme: ElevatedButtonThemeData(
        style: ElevatedButton.styleFrom(
          backgroundColor: psutBlue,
          foregroundColor: Colors.white,
          padding: const EdgeInsets.symmetric(vertical: 14),
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(14),
          ),
          textStyle: const TextStyle(fontWeight: FontWeight.w700),
        ),
      ),

      // ✅ Outlined Buttons
      outlinedButtonTheme: OutlinedButtonThemeData(
        style: OutlinedButton.styleFrom(
          foregroundColor: psutBlue,
          side: const BorderSide(color: psutBlue),
          padding: const EdgeInsets.symmetric(vertical: 14),
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(14),
          ),
        ),
      ),

      // ✅ TextFields Style
      inputDecorationTheme: InputDecorationTheme(
        filled: true,
        fillColor: Colors.white,
        contentPadding: const EdgeInsets.symmetric(horizontal: 14, vertical: 14),

        border: OutlineInputBorder(
          borderRadius: BorderRadius.circular(14),
          borderSide: BorderSide.none,
        ),

        enabledBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(14),
          borderSide: BorderSide.none,
        ),

        focusedBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(14),
          borderSide: const BorderSide(color: psutBlue, width: 1.5),
        ),

        errorBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(14),
          borderSide: const BorderSide(color: Colors.red),
        ),

        labelStyle: const TextStyle(fontWeight: FontWeight.w600),
      ),

      // ✅ FAB style
      floatingActionButtonTheme: const FloatingActionButtonThemeData(
        backgroundColor: psutGold,
        foregroundColor: Colors.black,
      ),

      // ✅ Bottom Nav style (if you use it)
      bottomNavigationBarTheme: const BottomNavigationBarThemeData(
        selectedItemColor: psutBlue,
        unselectedItemColor: Colors.grey,
        showSelectedLabels: true,
        showUnselectedLabels: true,
      ),
    );

    return MaterialApp(
      title: "PSUT Lost & Found",
      debugShowCheckedModeBanner: false,
      theme: theme,
      home: StreamBuilder<User?>(
        stream: FirebaseAuth.instance.authStateChanges(),
        builder: (context, snap) {
          if (snap.connectionState == ConnectionState.waiting) {
            return const Scaffold(
              body: Center(child: CircularProgressIndicator()),
            );
          }
          return snap.hasData ? const HomeScreen() : const LoginScreen();
        },
      ),
    );
  }
}
