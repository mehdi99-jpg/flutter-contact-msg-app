import 'dart:convert';
import 'package:http/http.dart' as http;
import '../models/contact.dart';
import '../models/message.dart';

class ApiService {
  // Configurable base URL. We use localhost as default, but for Android emulator,
  // 10.0.2.2 should be used.
  static String baseUrl = 'http://localhost:3000';

  // Automatically detect platform or allow setting it.
  // In a real application, you can set ApiService.baseUrl = 'http://10.0.2.2:3000' for Android emulators.

  Future<List<Contact>> fetchContacts() async {
    try {
      final response = await http.get(Uri.parse('$baseUrl/contacts'));
      if (response.statusCode == 200) {
        final List<dynamic> data = json.decode(response.body);
        return data.map((json) => Contact.fromJson(json)).toList();
      } else {
        throw Exception('Failed to load contacts');
      }
    } catch (e) {
      // If localhost fails and we might be on emulator, we can try to output a warning or throw
      rethrow;
    }
  }

  Future<List<Message>> fetchMessagesForContact(int contactId) async {
    final response = await http.get(Uri.parse('$baseUrl/messages?contactID=$contactId'));
    if (response.statusCode == 200) {
      final List<dynamic> data = json.decode(response.body);
      return data.map((json) => Message.fromJson(json)).toList();
    } else {
      throw Exception('Failed to load messages');
    }
  }

  Future<Message> sendMessage(Message message) async {
    final response = await http.post(
      Uri.parse('$baseUrl/messages'),
      headers: {'Content-Type': 'application/json'},
      body: json.encode(message.toJson()),
    );
    if (response.statusCode == 201 || response.statusCode == 200) {
      return Message.fromJson(json.decode(response.body));
    } else {
      throw Exception('Failed to send message');
    }
  }

  // Basic authentication simulation
  Future<bool> authenticate(String username, String password) async {
    // PDF requests basic authentication. Here we simulate it or check a mock user.
    // If we wanted to hit an actual auth endpoint on json-server we could,
    // but since json-server is stateless and doesn't do auth by default,
    // a basic local credential check or mock API check is standard.
    await Future.delayed(const Duration(milliseconds: 600)); // Simulate network latency
    if (username.toLowerCase() == 'admin' && password == 'admin') {
      return true;
    }
    if (username.toLowerCase() == 'hyndi' && password == 'password') {
      return true;
    }
    return false;
  }
}
