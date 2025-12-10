import 'package:flutter/material.dart';
import 'ApiService.dart'; // Ensure this import is correct
import 'package:shared_preferences/shared_preferences.dart';

class ExpenseScreen extends StatefulWidget {
  final String groupId;

  const ExpenseScreen({Key? key, required this.groupId}) : super(key: key);

  @override
  _ExpenseScreenState createState() => _ExpenseScreenState();
}

class _ExpenseScreenState extends State<ExpenseScreen> {
  List<dynamic> transactions = [];
  bool isLoading = true;

  @override
  void initState() {
    super.initState();
    _loadData();
  }

 // Inside _ExpenseScreenState class

Future<void> _loadData() async {
  try {
    final prefs = await SharedPreferences.getInstance();
    final String? uuid = prefs.getString('userid');

    // 1. Check if User ID exists (Safety First)
    if (uuid == null) {
      print("[AYUSH]: Error - User ID is NULL. Cannot fetch expenses.");
      setState(() => isLoading = false);
      return;
    }

    // 2. Now it is safe to use the ID
    final myUserId = uuid; 
    
    // 3. Pass BOTH arguments here
    final data = await ApiService.fetchTransactions(uuid, widget.groupId);
    
    if (mounted) {
      setState(() {
        transactions = data;
        isLoading = false;
      });
    }
  } catch (e) {
    print("[AYUSH]: Error loading expenses: $e");
    if (mounted) setState(() => isLoading = false);
  }
}

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: Text("Expenses"), backgroundColor: Colors.teal),
      body: isLoading
          ? Center(child: CircularProgressIndicator())
          : ListView.builder(
              itemCount: transactions.length,
              itemBuilder: (context, index) {
                final txn = transactions[index];

                // 1. Parse JSON keys safely
                String type = txn['type'] ?? 'expense';
                String description = txn['description'] ?? 'No Description';
                
                // Handle numbers safely (JSON integers vs doubles)
                double totalAmount = (txn['total_amount'] as num).toDouble();
                double myShare = (txn['myshare'] as num).toDouble();

                // 2. Logic for Display
                // Since we don't know who paid, we focus on "My Wallet Impact"
                Color amountColor;
                String amountText;

                if (type == 'settlement' || myShare > 0) {
                  // Money coming IN (or debt paid off)
                  amountColor = Colors.blue;
                  amountText = "+₹${myShare.toStringAsFixed(2)}";
                } else {
                  // Money going OUT (Expense)
                  amountColor = Colors.red;
                  // Show "You share: -100"
                  amountText = "Share: ₹${myShare.toStringAsFixed(2)}"; 
                }

                return ListTile(
                  contentPadding: EdgeInsets.symmetric(horizontal: 16, vertical: 8),
                  leading: Container(
                    padding: EdgeInsets.all(12),
                    decoration: BoxDecoration(
                      color: Colors.grey[200],
                      borderRadius: BorderRadius.circular(8),
                    ),
                    child: Icon(
                      type == 'settlement' ? Icons.handshake : Icons.receipt_long,
                      color: Colors.teal,
                    ),
                  ),
                  title: Text(
                    description,
                    style: TextStyle(fontWeight: FontWeight.bold, fontSize: 16),
                  ),
                  subtitle: Text(
                    "Total Bill: ₹${totalAmount.toStringAsFixed(2)}",
                    style: TextStyle(color: Colors.grey[600]),
                  ),
                  trailing: Column(
                    mainAxisAlignment: MainAxisAlignment.center,
                    crossAxisAlignment: CrossAxisAlignment.end,
                    children: [
                      Text(
                        type == 'settlement' ? "Settlement" : "Expense",
                        style: TextStyle(fontSize: 10, color: Colors.grey),
                      ),
                      Text(
                        amountText,
                        style: TextStyle(
                          color: amountColor,
                          fontWeight: FontWeight.bold,
                          fontSize: 15,
                        ),
                      ),
                    ],
                  ),
                );
              },
            ),
    );
  }
}