import 'dart:convert';
import 'package:http/http.dart' as http;
import '../constants.dart';

class VolunteerApplicationService {
  Future<Map<String, dynamic>> applyForVolunteer(Map<String, dynamic> application) async {
    final response = await http.post(
      Uri.parse('$host/api/volunteer-applications'),
      headers: {
        'Content-Type': 'application/json',
      },
      body: jsonEncode(application),
    );

    if (response.statusCode == 200 || response.statusCode == 201) {
      return jsonDecode(response.body);
    } else {
      throw Exception("Failed to apply: ${response.body}");
    }
  }

  Future<List<dynamic>> getApplicationsByVolunteer(String volunteerId) async {
    final response = await http.get(Uri.parse('$host/api/volunteer-applications/volunteer/$volunteerId'));
    return jsonDecode(response.body)['data'];
  }

  Future<List<dynamic>> getApplicationsByUser(String userId) async {
    final response = await http.get(Uri.parse('$host/api/volunteer-applications/user/$userId'));
    return jsonDecode(response.body)['data'];
  }
}
