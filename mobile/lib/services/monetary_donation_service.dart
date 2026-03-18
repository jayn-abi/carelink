import 'dart:convert';
import 'package:http/http.dart' as http;
import '../models/monetary_donation_model.dart';
import '../constants.dart'; // <-- to use `host`

class MonetaryService {
  final String baseUrl = '$host/api/monetary-donations';

 Future<MonetaryDonation> uploadReceiptDonation({
  required String needId,
  required String donorName,
  required int amount,
  required String paymentType,
  required String receiptPath,
  String? donorEmail,
  String? donorPhone,
  bool isRecurring = false,
}) async {
  final url = Uri.parse('$host/api/monetary-donations/upload-receipt');

  var request = http.MultipartRequest("POST", url)
    ..fields['needId'] = needId
    ..fields['donorName'] = donorName
    ..fields['amount'] = amount.toString()
    ..fields['paymentType'] = paymentType
    ..fields['isRecurring'] = isRecurring.toString();

  if (donorEmail != null) request.fields['donorEmail'] = donorEmail;
  if (donorPhone != null) request.fields['donorPhone'] = donorPhone;

  request.files.add(await http.MultipartFile.fromPath('receipt', receiptPath));

  final response = await request.send();
  final responseBody = await response.stream.bytesToString();

  if (response.statusCode != 200 && response.statusCode != 201) {
    throw Exception('Failed to upload donation: $responseBody');
  }

  final data = jsonDecode(responseBody);
  return MonetaryDonation.fromJson(data);
}

}
