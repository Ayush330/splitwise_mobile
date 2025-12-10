import 'package:flutter/material.dart';
import 'dart:convert';
import 'main_screen.dart';


class AccountScreen extends StatefulWidget {
  @override
  _AccountScreenState createState() => _AccountScreenState();
}

class _AccountScreenState extends State<AccountScreen> {
  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: Text("Account"), backgroundColor: Colors.teal),
      body: Center(child: Text("Account Screen")),
    );
  }
}
