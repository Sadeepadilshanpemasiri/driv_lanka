import 'package:driv_lanka/screen/login_screen.dart';
import 'package:driv_lanka/screen/signup_screen.dart';
import 'package:driv_lanka/screen/home_screen.dart';
import 'package:flutter/material.dart';
import 'package:supabase_flutter/supabase_flutter.dart';
import 'package:driv_lanka/screen/home_screen.dart'; 


Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized();

  await Supabase.initialize(
    url: 'https://epvulhgphbeixdibnmlh.supabase.co',
    anonKey: 'eyJhbGciOiJIUzI1NiIsInR5cCI6IkpXVCJ9.eyJpc3MiOiJzdXBhYmFzZSIsInJlZiI6ImVwdnVsaGdwaGJlaXhkaWJubWxoIiwicm9sZSI6ImFub24iLCJpYXQiOjE3NjIxOTgwNzMsImV4cCI6MjA3Nzc3NDA3M30.-MOAMlFxKdEKqdXAVQvHHrIcA6DklOqzEXpx3I9Y3I8',
  );

  runApp(DriveLankaApp());
}

class DriveLankaApp extends StatelessWidget {
  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'DriveLanka',
      debugShowCheckedModeBanner: false,
      theme: ThemeData(
        brightness: Brightness.dark,
        scaffoldBackgroundColor: const Color(0xFF1E1E1E),
        primaryColor: Colors.greenAccent,
      ),
      home: LoginScreen(),
      routes: {
        '/login': (context) => LoginScreen(),
        '/signup': (context) => SignUpScreen(),
        '/home': (context) => const HomeScreen(),

      },
    );
  }
}
