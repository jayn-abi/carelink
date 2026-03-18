import 'dart:convert';
import 'package:http/http.dart' as http;
import '../models/in_kind_donation_model.dart';
import '../constants.dart';

class InKindDonationService {
  final String baseUrl = '$host/api/in-kind-donations';

  Future<List<InKindDonation>> fetchAllDonations() async {
    try {
      final response = await http.get(Uri.parse(baseUrl));

      if (response.statusCode == 200) {
        final decoded = jsonDecode(response.body);

        if (decoded is List) {
          return decoded
              .map((json) => InKindDonation.fromJson(json as Map<String, dynamic>))
              .toList();
        } else if (decoded is Map<String, dynamic>) {
          return [InKindDonation.fromJson(decoded)];
        } else {
          return [];
        }
      } else {
        throw Exception(
            'Failed to load in-kind donations. Status code: ${response.statusCode}');
      }
    } catch (e) {
      print('Error fetching in-kind donations: $e');
      return [];
    }
  }

  Future<bool> createInKindDonation(InKindDonation donation) async {
    try {
      final response = await http.post(
        Uri.parse(baseUrl),
        headers: {'Content-Type': 'application/json'},
        body: jsonEncode(donation.toJson()),
      );

      print("📤 Sending donation: ${jsonEncode(donation.toJson())}");
      print("📥 Response status: ${response.statusCode}");
      print("📥 Response body: ${response.body}");

      return response.statusCode == 201 || response.statusCode == 200;
    } catch (e) {
      print('❌ Error creating donation: $e');
      return false;
    }
  }
}
