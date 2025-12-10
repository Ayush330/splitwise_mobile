import 'package:flutter/material.dart';
import 'package:http/http.dart' as http;
import 'dart:convert';

class AddExpenseScreen extends StatefulWidget {
  @override
  _AddExpenseScreenState createState() => _AddExpenseScreenState();
}

class _AddExpenseScreenState extends State<AddExpenseScreen> {
  final TextEditingController _descController = TextEditingController();
  final TextEditingController _amountController = TextEditingController();

  bool isLoading = false;

  // UUIDs
  final String userId = "3614485f-c9ce-11f0-b931-0242ac150002";
  final String groupId = "de9d5acc-c9d9-11f0-b931-0242ac150002";
  final String splitUserId = "e6cbe741-c9cd-11f0-b931-0242ac150002";

  Future<void> submitExpense() async {
    if (_descController.text.isEmpty || _amountController.text.isEmpty) {
      showError("Please fill all the fields");
      return;
    }

    setState(() => isLoading = true);

    // FIX 1: Convert String to Integer
    int amount = int.parse(_amountController.text);

    // FIX 2: Match the JSON keys to your Go Backend Structs
    var body = {
      "groupid": groupId,        // changed from groupid
      "payer_id": userId,
      "total_amount": amount,     // sending int, not string
      "description": _descController.text,
      "users": [           // changed from users
        {
          "userid": splitUserId, // changed from userid
          "amount": amount
        }
      ]
    };

    try {
      // FIX 3: Check your Go route. Yesterday it was /add_expense
      var url = Uri.parse("http://localhost:8080/createExpense"); 
      
      var response = await http.post(
        url,
        headers: {"Content-Type": "application/json"},
        body: jsonEncode(body),
      );

      if (response.statusCode == 200) {
        // Success: Close the screen and return 'true' to trigger refresh
        Navigator.pop(context, true); 
      } else {
        showError("Server Error: ${response.body}");
      }
    } catch (e) {
      showError("Connection Error: $e");
    } finally {
      // FIX 4: Added semicolon
      setState(() => isLoading = false);
    }
  }

  // FIX 5: Moved inside the class
  void showError(String msg) {
    ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text(msg)));
  }

  // FIX 6: Moved inside the class
  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: Text("Add New Expense"),
        backgroundColor: Colors.green,
      ),
      body: Padding(
        padding: const EdgeInsets.all(20.0),
        child: Column(
          children: [
            TextField(
              controller: _descController,
              decoration: InputDecoration(
                labelText: "Description (e.g. Lunch with friends)",
              ),
            ),
            SizedBox(height: 20),
            TextField(
              controller: _amountController,
              decoration: InputDecoration(
                labelText: "Amount (e.g. 100)",
              ),
              keyboardType: TextInputType.number, // Adds numeric keyboard
            ),
            SizedBox(height: 40),
            SizedBox(
              width: double.infinity,
              child: ElevatedButton(
                onPressed: isLoading ? null : submitExpense,
                style: ElevatedButton.styleFrom(
                  padding: EdgeInsets.all(15),
                  backgroundColor: Colors.black,
                ),
                child: Text(isLoading ? "Saving..." : "Add Expense"),
              ),
            ),
          ],
        ),
      ),
    );
  }
}