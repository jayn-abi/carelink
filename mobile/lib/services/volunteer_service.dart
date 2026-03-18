import 'dart:convert';
import 'package:http/http.dart';
import '../constants.dart';
import '../models/volunteer_model.dart';

class VolunteerService {
  List<Volunteer> listData = [];

  // Fetch all volunteers
  Future<List<Volunteer>> getAllVolunteers({String? category}) async {
    final url = category != null && category.isNotEmpty && category != 'All'
        ? '$host/api/volunteers?category=$category'
        : '$host/api/volunteers';

    print('Fetching volunteers from $url');

    Response response = await get(Uri.parse(url));
    print('Response status: ${response.statusCode}');
    print('Response body: ${response.body}');

    if (response.statusCode == 200) {
      final decoded = jsonDecode(response.body);

      if (decoded['data'] is List) {
        listData = (decoded['data'] as List)
            .map((item) => Volunteer.fromJson(item))
            .toList();
      } else {
        listData = [];
      }
      return listData;
    } else {
      throw Exception('Failed to load volunteers: ${response.statusCode}');
    }
  }

  // Create a new volunteer opportunity
  Future<Map> createVolunteer(Volunteer volunteer) async {
    final response = await post(
      Uri.parse('$host/api/volunteers'),
      headers: {
        'Content-Type': 'application/json',
        'Accept': 'application/json',
      },
      body: jsonEncode({
        "title": volunteer.title,
        "orphanageName": volunteer.orphanageName,
        "description": volunteer.description,
        "category": volunteer.category,
        "date": volunteer.date.toIso8601String(),
        "duration": volunteer.duration,
        "location": volunteer.location,
        "skills": volunteer.skills,
        "volunteersNeeded": volunteer.volunteersNeeded,
        "imageUrl": volunteer.imageUrl,
      }),
    );

    print('Create volunteer status: ${response.statusCode}');
    print('Create volunteer body: ${response.body}');

    if (response.statusCode == 200 || response.statusCode == 201) {
      return jsonDecode(response.body);
    } else {
      throw Exception(
        'Failed to create volunteer: ${response.statusCode} ${response.body}',
      );
    }
  }

  // ✅ Join volunteer opportunity (new API)
  Future<Map> joinVolunteer({
    required String id, // volunteerId
    required String userId,
    required String name,
    required List<String> skills,
    required DateTime availability,
    required String motivation,
    String? additionalInfo,
    required bool agreedToTerms,
  }) async {
    final response = await post(
      Uri.parse('$host/api/volunteer-applications/$id/apply'), // ✅ new route
      headers: {
        'Content-Type': 'application/json',
        'Accept': 'application/json',
      },
      body: jsonEncode({
        "userId": userId,
        "name": name,
        "skills": skills,
        "availability": availability.toIso8601String(),
        "motivation": motivation,
        "additionalInfo": additionalInfo ?? "",
        "agreedToTerms": agreedToTerms,
      }),
    );

    print('Join volunteer status: ${response.statusCode}');
    print('Join volunteer body: ${response.body}');

    if (response.statusCode == 200 || response.statusCode == 201) {
      return jsonDecode(response.body);
    } else {
      throw Exception(
        'Failed to join volunteer: ${response.statusCode} ${response.body}',
      );
    }
  }
}
