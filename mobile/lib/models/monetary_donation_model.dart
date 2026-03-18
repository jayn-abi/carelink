class MonetaryDonation {
  final String id;
  final String needId;
  final String orphanageName; // ✅ keep name
  final String donorName;
  final String donorEmail;
  final String donorPhone;
  final double amount;
  final String paymentType;
  final String receiptUrl;
  final bool isRecurring;
  final String status;
  final DateTime createdAt;

  MonetaryDonation({
    required this.id,
    required this.needId,
    required this.orphanageName,
    required this.donorName,
    required this.donorEmail,
    required this.donorPhone,
    required this.amount,
    required this.paymentType,
    required this.receiptUrl,
    required this.isRecurring,
    required this.status,
    required this.createdAt,
  });

  factory MonetaryDonation.fromJson(Map<String, dynamic> json) {
    return MonetaryDonation(
      id: json['_id'] ?? '',
      needId: json['needId'] ?? '',
      orphanageName: json['orphanageName'] ?? '',
      donorName: json['donorName'] ?? '',
      donorEmail: json['donorEmail'] ?? '',
      donorPhone: json['donorPhone'] ?? '',
      amount: (json['amount'] ?? 0).toDouble(),
      paymentType: json['paymentType'] ?? '',
      receiptUrl: json['receiptUrl'] ?? '',
      isRecurring: json['isRecurring'] ?? false,
      status: json['status'] ?? 'pending',
      createdAt: DateTime.tryParse(json['createdAt'] ?? '') ?? DateTime.now(),
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'needId': needId,
      'orphanageName': orphanageName,
      'donorName': donorName,
      'donorEmail': donorEmail,
      'donorPhone': donorPhone,
      'amount': amount,
      'paymentType': paymentType,
      'receiptUrl': receiptUrl,
      'isRecurring': isRecurring,
      'status': status,
      'createdAt': createdAt.toIso8601String(),
    };
  }
}
