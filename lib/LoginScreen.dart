import 'package:flutter/material.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:http/http.dart' as http;
import 'dart:convert';
import 'main_screen.dart'; // Make sure this import matches your home screen file

class LoginScreen extends StatefulWidget {
  @override
  _LoginScreenState createState() => _LoginScreenState();
}

// FIX 1: Fixed typo (Scren -> Screen)
class _LoginScreenState extends State<LoginScreen> {
  
  // FIX 2: Define the loading state variable
  bool isLoading = false;

  // Add controllers so we can type into the boxes
  final TextEditingController _emailController = TextEditingController();
  final TextEditingController _passwordController = TextEditingController();

  Future<void> handleLogin() async {
    setState(() => isLoading = true);
    
    try {
      // Use localhost because you set up 'adb reverse'
      var url = Uri.parse("http://localhost:8080/login");
      
      var requestBody = {
        "email": _emailController.text, // Use the real input
        "password": _passwordController.text
      };

      var response = await http.post(
        url, 
        headers: {"Content-Type": "application/json"}, // Go usually needs this
        body: json.encode(requestBody)
      );

      if (response.statusCode == 200) {
        var responseData = json.decode(response.body);
        final prefs = await SharedPreferences.getInstance();
        
        // FIX 3: SAVE THE DATA!
        // We capture the UUID from the server and write it to disk.
        // This key 'user_uuid' MUST match the one in main.dart checkLoginStatus()
        String uuid = responseData['user']['uuid'];
        print("fetched UUID: $uuid");
        await prefs.setString('userid', uuid);

        if (mounted) {
          Navigator.pushReplacement(
            context,
            MaterialPageRoute(builder: (context) => MainScreen()) // Navigate to Tabs
          );
        }
      } else {
        print("Login failed: ${response.body}");
        // Optional: Show a snackbar here
      }
    } catch (e) {
      print("Error: $e");
    } finally {
      if (mounted) {
        setState(() => isLoading = false);
      }
    }
  }

  // FIX 4: The missing Build method
  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: Text("Login"), backgroundColor: Colors.teal),
      body: Padding(
        padding: const EdgeInsets.all(20.0),
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            TextField(
              controller: _emailController,
              decoration: InputDecoration(labelText: "Email"),
            ),
            TextField(
              controller: _passwordController,
              decoration: InputDecoration(labelText: "Password"),
              obscureText: true,
            ),
            SizedBox(height: 20),
            isLoading 
              ? CircularProgressIndicator()
              : ElevatedButton(
                  onPressed: handleLogin,
                  child: Text("Login"),
                  style: ElevatedButton.styleFrom(
                    backgroundColor: Colors.teal,
                    foregroundColor: Colors.white
                  ),
                )
          ],
        ),
      ),
    );
  }
}