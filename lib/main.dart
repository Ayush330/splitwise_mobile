import 'package:flutter/material.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'dart:convert';
import 'main_screen.dart';
import 'LoginScreen.dart';


void main() {
    runApp(MyApp());
//   runApp(MaterialApp(
//     debugShowCheckedModeBanner: false, // Hides the ugly "Debug" banner
//     theme: ThemeData(
//       primarySwatch: Colors.teal, // Professional Fintech color
//       useMaterial3: true,         // Enables modern Google design
//     ),
//     home: MainScreen(),
//   ));
}

class MyApp extends StatefulWidget{
    @override
    _MyAppState createState() => _MyAppState();
}

class _MyAppState extends State<MyApp>{
    bool isLoading = true;
    bool isLoggedIn = false;

    @override
    void initState() {
        super.initState();
        checkLoginStatus();
    }

    Future<void> checkLoginStatus() async{
        final prefs = await SharedPreferences.getInstance();
        final String? uuid = prefs.getString('userid');
        print("UUID: $uuid");
        setState(() {
            isLoggedIn = (uuid != null && uuid.isNotEmpty);
            isLoading = false;
        });
    }

    @override
  Widget build(BuildContext context) {
    if (isLoading) {
      // While checking disk, show a blank loading screen
      return MaterialApp(home: Scaffold(body: Center(child: CircularProgressIndicator())));
    }
    print("IsLoggedIn: $isLoggedIn");
    return MaterialApp(
      debugShowCheckedModeBanner: false,
      theme: ThemeData(
        primarySwatch: Colors.teal,
        useMaterial3: true,
      ),
      // IF Logged In -> Go to MainScreen
      // ELSE -> Go to LoginScreen
      home: isLoggedIn ? MainScreen() : LoginScreen(),
    );
  }
}

