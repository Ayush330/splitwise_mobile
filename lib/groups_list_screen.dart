import 'package:flutter/material.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'dart:convert'; // Not strictly needed if ApiService handles decoding, but harmless
import 'ApiService.dart';
import 'expense_screen.dart'; 

class GroupsListScreen extends StatefulWidget {
  @override
  _GroupsListScreenState createState() => _GroupsListScreenState();
}

class _GroupsListScreenState extends State<GroupsListScreen> {
  List<dynamic> groups = [];
  bool isLoading = true;

  @override
  void initState() {
    super.initState();
    fetchGroups();
  }

  Future<void> fetchGroups() async {
    try {
      final prefs = await SharedPreferences.getInstance();
      final String? uuid = prefs.getString('userid');

      // Safety Check: Don't crash if user isn't logged in
      if (uuid == null) {
        print("[AYUSH]: User ID is null. logging out...");
        setState(() => isLoading = false);
        return; 
      }

      final String userId = uuid; // Now safe to use without '!'
      
      // Call API
      List<dynamic> fetchedGroups = await ApiService.fetchGroups(userId);
      
      if (mounted) {
        setState(() {
          groups = fetchedGroups;
          isLoading = false;
        });
      }
    } catch (e) {
      print("[AYUSH]: fetchGroups failed $e");
      if (mounted) setState(() => isLoading = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: Text("Groups"), backgroundColor: Colors.teal),
      body: isLoading 
        ? Center(child: CircularProgressIndicator()) 
        : ListView.builder(
            itemCount: groups.length,
            itemBuilder: (context, index) {
              var group = groups[index];
              
              // 1. Calculate Logic
              double balance = (group['balance'] as num).toDouble();
              String statusText;
              Color statusColor;

              if (balance == 0) {
                statusText = "Settled up";
                statusColor = Colors.grey;
              } else if (balance < 0) {
                statusText = "You owe ₹${balance.abs().toStringAsFixed(2)}";
                statusColor = Colors.red;
              } else {
                statusText = "You are owed ₹${balance.toStringAsFixed(2)}";
                statusColor = Colors.green;
              }

              // 2. Return UI
              return ListTile(
                leading: Icon(Icons.group_work, size: 40, color: Colors.teal),
                title: Text(group['group_name'], style: TextStyle(fontWeight: FontWeight.bold)),
                subtitle: Text(
                    statusText,
                    style: TextStyle(color: statusColor, fontWeight: FontWeight.bold),
                ),
                onTap: () {
                  Navigator.push(
                    context,
                    MaterialPageRoute(
                      // Make sure your Go backend sends "group_id" exactly like this!
                      builder: (context) => ExpenseScreen(groupId: group['group_id']),
                    ),
                  );
                },
              );
            },
          ),
      floatingActionButton: FloatingActionButton(
        onPressed: () {
        },
        child: Icon(Icons.group_add),
        backgroundColor: Colors.teal,
      ),
    );
  }
}