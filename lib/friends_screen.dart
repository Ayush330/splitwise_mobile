import 'package:flutter/material.dart';
import 'dart:convert';
import 'main_screen.dart';


class FriendsScreen extends StatefulWidget {
  @override
  _FriendsScreenState createState() => _FriendsScreenState();
}

class _FriendsScreenState extends State<FriendsScreen> {
  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: Text("Friends"), backgroundColor: Colors.teal),
      body: Center(child: Text("Friends Screen")),
    );
  }
}