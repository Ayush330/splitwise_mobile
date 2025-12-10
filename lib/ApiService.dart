import 'dart:convert';
import 'package:http/http.dart' as http;


class ApiService{
    static const String baseUrl = "http://localhost:8080";

    static Future<List<dynamic>> fetchGroups(String userId) async{
        final url = Uri.parse("$baseUrl/users/$userId/groups");
        try{
            final response = await http.get(url);
            if(response.statusCode == 200){
                final Map<String, dynamic> data =  json.decode(response.body);
                final responseBody = data['response'];
                print("[AYUSH]: fetchGroups success $responseBody");
                return responseBody;
            }else{
                print("[AYUSH]: fetchGroups failed ${response.statusCode}");
                throw Exception("Server Error: ${response.statusCode}");
            }
        }catch(e){
            print("[AYUSH]: fetchGroups failed $e");
            rethrow;
        }
    }

    static Future<List<dynamic>> fetchTransactions(String userId,String groupId) async {
        final url = Uri.parse("$baseUrl/users/$userId/groups/$groupId/expenses"); 
        try {
            final response = await http.get(url);

            if (response.statusCode == 200) {
                final Map<String, dynamic> data = json.decode(response.body);
                final transactions = data['response'] ?? []; 
                print("[AYUSH]: fetchTransactions success (${transactions.length} items)");
                return transactions;
            } else {
                throw Exception("Server Error: ${response.statusCode}");
            }
        } catch (e) {
            print("[AYUSH]: fetchTransactions failed $e");
            rethrow;
        }
    }
}