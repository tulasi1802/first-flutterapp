import 'package:flutter/material.dart';
import 'package:firebase_core/firebase_core.dart';
import 'firebase_options.dart'; // Run flutterfire configure to generate this file

import 'screens/login_screen.dart';
import 'screens/home_screen.dart';
import 'screens/booking_screen.dart';
import 'screens/bus_details_screen.dart';
import 'models/bus_model.dart';
import 'package:google_fonts/google_fonts.dart';

void main() async {
  WidgetsFlutterBinding.ensureInitialized();
  await Firebase.initializeApp(options: DefaultFirebaseOptions.currentPlatform);
  runApp(MyApp());
}

class MyApp extends StatelessWidget {
  static final _theme = ThemeData(
    colorScheme: ColorScheme.fromSeed(seedColor: Colors.indigo),
    textTheme: GoogleFonts.poppinsTextTheme(),

    useMaterial3: true,
    elevatedButtonTheme: ElevatedButtonThemeData(
      style: ElevatedButton.styleFrom(
        shape: StadiumBorder(),
        textStyle: TextStyle(fontWeight: FontWeight.bold),
      ),
    ),
  );

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      debugShowCheckedModeBanner: false,
      title: 'Premium Bus Booking',
      theme: _theme,
      initialRoute: LoginScreen.routeName,
      routes: {
        LoginScreen.routeName: (_) => LoginScreen(),
        HomeScreen.routeName: (_) => HomeScreen(),
        BookingScreen.routeName: (_) => BookingScreen(),
      },
      onGenerateRoute: (settings) {
        if (settings.name == BusDetailsScreen.routeName) {
          final args = settings.arguments;
          if (args is Map<String, dynamic>) {
            final BusModel? bus = args['bus'] as BusModel?;
            final DateTime? travelDate = args['travelDate'] as DateTime?;
            if (bus != null && travelDate != null) {
              return MaterialPageRoute(
                builder: (_) => BusDetailsScreen(bus: bus, travelDate: travelDate),
              );
            }
          }
          return MaterialPageRoute(
            builder: (_) => Scaffold(body: Center(child: Text('Invalid arguments for Bus Details Screen'))),
          );
        }
        // Unknown route fallback
        return MaterialPageRoute(
          builder: (_) => Scaffold(body: Center(child: Text('Page not found'))),
        );
      },
    );
  }
}
