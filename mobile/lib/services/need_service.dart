import 'dart:convert';
import 'package:http/http.dart' as http;
import '../constants.dart';
import '../models/need_model.dart';

class NeedService {
  List<Need> listData = [];

  // Fetch all needs
  Future<List<Need>> getAllNeeds() async {
    final url = '$host/api/needs';
    print('Fetching needs from $url');

    final response = await http.get(Uri.parse(url));
    print('Response status: ${response.statusCode}');
    print('Response body: ${response.body}');

    if (response.statusCode == 200) {
      final data = jsonDecode(response.body);

      if (data is List) {
        listData =
            data.map((item) => Need.fromJson(item as Map<String, dynamic>)).toList();
      } else if (data is Map<String, dynamic> && data.containsKey('needs')) {
        listData = (data['needs'] as List)
            .map((item) => Need.fromJson(item as Map<String, dynamic>))
            .toList();
      } else {
        listData = [];
      }

      return listData;
    } else {
      throw Exception('Failed to load needs: ${response.statusCode}');
    }
  }

  // Create a new need
  Future<Map<String, dynamic>> createNeed(Need need) async {
    final response = await http.post(
      Uri.parse('$host/api/needs'),
      headers: {
        'Content-Type': 'application/json',
        'Accept': 'application/json',
      },
      // ✅ only valid fields are sent (thanks to fixed Need.toJson())
      body: jsonEncode(need.toJson()),
    );

    print('Create need status: ${response.statusCode}');
    print('Create need body: ${response.body}');

    if (response.statusCode == 200 || response.statusCode == 201) {
      return jsonDecode(response.body) as Map<String, dynamic>;
    } else {
      throw Exception(
          'Failed to create need: ${response.statusCode} ${response.body}');
    }
  }

  // Update an existing need
  Future<Map<String, dynamic>> updateNeed(String id, Need need) async {
    final response = await http.put(
      Uri.parse('$host/api/needs/$id'),
      headers: {
        'Content-Type': 'application/json',
        'Accept': 'application/json',
      },
      body: jsonEncode(need.toJson()),
    );

    print('Update need status: ${response.statusCode}');
    print('Update need body: ${response.body}');

    if (response.statusCode == 200 || response.statusCode == 201) {
      return jsonDecode(response.body) as Map<String, dynamic>;
    } else {
      throw Exception(
          'Failed to update need: ${response.statusCode} ${response.body}');
    }
  }

  // Delete a need
  Future<void> deleteNeed(String id) async {
    final response = await http.delete(
      Uri.parse('$host/api/needs/$id'),
      headers: {
        'Accept': 'application/json',
      },
    );

    print('Delete need status: ${response.statusCode}');
    print('Delete need body: ${response.body}');

    if (response.statusCode != 200 && response.statusCode != 201) {
      throw Exception(
          'Failed to delete need: ${response.statusCode} ${response.body}');
    }
  }
}
