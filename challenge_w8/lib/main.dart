import 'package:flutter/material.dart';
import 'package:challenge_w8/page/data_todo.dart';
import 'package:challenge_w8/page/home_page.dart';
import 'package:challenge_w8/page/login_page.dart';
import 'package:challenge_w8/page/register_page.dart';
import 'package:challenge_w8/page/welcome_page.dart';

void main() {
  WidgetsFlutterBinding.ensureInitialized();
  runApp(const MyApp());
}

class MyApp extends StatelessWidget {
  const MyApp({super.key});

  // This widget is the root of your application.
  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      debugShowCheckedModeBanner: false,
      initialRoute: 'welcome_screen',
      routes: {
        'welcome_screen': (context) => WelcomeScreen(),
        'register_screen': (context) => RegistrationScreen(),
        'login_screen': (context) => LoginScreen(),
        'home_screen': (context) => HomeScreen(),
        'data_todo': (context) => DataMhs(),
      },
    ); // MaterialApp
  }
}
