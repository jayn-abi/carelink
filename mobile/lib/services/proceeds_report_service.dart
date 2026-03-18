import 'dart:convert';
import 'package:http/http.dart' as http;
import '../constants.dart';
import '../models/proceeds_report_model.dart';

class ProceedsReportService {
  Future<ProceedsReport> fetchReport(String month, {String orphanageId = "all"}) async {
    final url = Uri.parse("$host/api/proceeds-report?month=$month&orphanageId=$orphanageId");

    final response = await http.get(url);

    if (response.statusCode != 200) {
      throw Exception("Failed to fetch report: ${response.body}");
    }

    final data = jsonDecode(response.body);
    return ProceedsReport.fromJson(data);
  }
}
