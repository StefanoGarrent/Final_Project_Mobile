import 'package:flutter/material.dart';
import 'services/auth_gate.dart';
import 'package:provider/provider.dart';
import 'services/home_provider.dart';
import 'services/auth_provider.dart';
import 'package:timezone/data/latest.dart' as tzdata;
import 'package:timezone/timezone.dart' as tz;
import 'package:google_fonts/google_fonts.dart';

import 'package:intl/date_symbol_data_local.dart';

Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized();

  await initializeDateFormatting('id_ID', null);

  tzdata.initializeTimeZones();
  tz.setLocalLocation(tz.getLocation('Asia/Jakarta'));

  runApp(
    MultiProvider(
      providers: [
        ChangeNotifierProvider(create: (context) => AuthProvider()),
        ChangeNotifierProvider(create: (context) => HomeProvider()),
      ],
      child: const MyApp(),
    ),
  );
}

class MyApp extends StatelessWidget {
  const MyApp({super.key});

  static const Color primaryGreen = Color(0xFF1A4314);
  static const Color accentBrown = Color(0xFFB99470);
  static const Color backgroundBeige = Color(0xFFFBF9F7);
  static const Color textBody = Color(0xFF3D452F);

  @override
  Widget build(BuildContext context) {
    final baseTextTheme = Theme.of(context).textTheme;
    final poppinsTheme = GoogleFonts.poppinsTextTheme(baseTextTheme)
        .apply(bodyColor: textBody, displayColor: textBody);

    return MaterialApp(
      title: 'Katalog Furniture',
      debugShowCheckedModeBanner: false,
      theme: ThemeData(
        colorScheme: ColorScheme.fromSeed(
          seedColor: primaryGreen,
          primary: primaryGreen,
          secondary: accentBrown,
          background: backgroundBeige,
          surface: Colors.white,
          onPrimary: Colors.white,
          onSurface: textBody,
        ),
        scaffoldBackgroundColor: backgroundBeige,
        textTheme: poppinsTheme.copyWith(
          headlineLarge: GoogleFonts.playfairDisplay(
            textStyle: poppinsTheme.headlineLarge,
            fontWeight: FontWeight.w700,
            color: textBody,
          ),
          headlineMedium: GoogleFonts.playfairDisplay(
            textStyle: poppinsTheme.headlineMedium,
            fontWeight: FontWeight.w700,
            color: textBody,
          ),
          headlineSmall: GoogleFonts.playfairDisplay(
            textStyle: poppinsTheme.headlineSmall,
            fontWeight: FontWeight.w700,
            color: textBody,
          ),
          titleLarge:
              poppinsTheme.titleLarge!.copyWith(fontWeight: FontWeight.w600, fontSize: 19),
        ),
        appBarTheme: AppBarTheme(
          backgroundColor: backgroundBeige,
          foregroundColor: textBody,
          elevation: 0,
          titleTextStyle: GoogleFonts.poppins(
            fontSize: 18,
            fontWeight: FontWeight.w600,
            color: textBody,
          ),
        ),
        bottomNavigationBarTheme: BottomNavigationBarThemeData(
          backgroundColor: Colors.white,
          selectedItemColor: primaryGreen,
          unselectedItemColor: Colors.grey[400],
          elevation: 3,
          type: BottomNavigationBarType.fixed,
        ),
        cardTheme: CardThemeData(
          elevation: 3,
          shadowColor: Colors.black.withOpacity(0.08),
          clipBehavior: Clip.antiAlias,
          color: Colors.white,
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(16.0),
          ),
        ),
        elevatedButtonTheme: ElevatedButtonThemeData(
          style: ElevatedButton.styleFrom(
            backgroundColor: primaryGreen,
            foregroundColor: Colors.white,
            shape: RoundedRectangleBorder(
              borderRadius: BorderRadius.circular(12.0),
            ),
            padding: const EdgeInsets.symmetric(vertical: 16, horizontal: 24),
            textStyle: GoogleFonts.poppins(
              fontWeight: FontWeight.w600,
              fontSize: 16,
            ),
          ),
        ),
        inputDecorationTheme: InputDecorationTheme(
          filled: true,
          fillColor: Colors.white,
          contentPadding:
              const EdgeInsets.symmetric(horizontal: 16, vertical: 14),
          border: OutlineInputBorder(
            borderRadius: BorderRadius.circular(12.0),
            borderSide: BorderSide(color: Colors.grey[300]!, width: 1.5),
          ),
          enabledBorder: OutlineInputBorder(
            borderRadius: BorderRadius.circular(12.0),
            borderSide: BorderSide(color: Colors.grey[300]!, width: 1.5),
          ),
          focusedBorder: OutlineInputBorder(
            borderRadius: BorderRadius.circular(12.0),
            borderSide: BorderSide(color: primaryGreen, width: 2),
          ),
        ),
        chipTheme: ChipThemeData(
          selectedColor: primaryGreen,
          backgroundColor: Colors.white,
          side: BorderSide(color: Colors.grey[300]!),
          labelStyle: TextStyle(color: textBody, fontWeight: FontWeight.w600),
          secondaryLabelStyle:
              const TextStyle(color: Colors.white, fontWeight: FontWeight.w600),
          padding: const EdgeInsets.symmetric(horizontal: 12.0, vertical: 10.0),
        ),
      ),
      home: const AuthGate(),
    );
  }
}
