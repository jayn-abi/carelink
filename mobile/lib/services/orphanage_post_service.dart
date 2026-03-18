import 'dart:convert';
import 'package:facebook_replication/constants.dart';
import 'package:http/http.dart' as http;
import '../models/orphanage_post_model.dart';

class OrphanagePostService {
  final String baseUrl = '$host/api/orphanagePosts'; // replace with your backend URL

  Future<List<OrphanagePost>> getAllPosts() async {
    final response = await http.get(Uri.parse(baseUrl));
    if (response.statusCode == 200) {
      final List<dynamic> data = json.decode(response.body);
      return data.map((json) => OrphanagePost.fromJson(json)).toList();
    } else {
      throw Exception('Failed to load posts');
    }
  }
}
