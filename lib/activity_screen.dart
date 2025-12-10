import 'package:flutter/material.dart';
import 'dart:convert';
import 'main_screen.dart';


class ActivityScreen extends StatefulWidget {
  @override
  _ActivityScreenState createState() => _ActivityScreenState();
}

class _ActivityScreenState extends State<ActivityScreen> {
  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: Text("Activity"), backgroundColor: Colors.teal),
      body: Center(child: Text("Activity Screen")),
    );
  }
}