class InKindDonation {
  final String needId;
  final String orphanageName;
  final String itemCategory;
  final String itemDescription;
  final double estimatedValue;
  final String deliveryMethod;
  final String donorName;
  final String donorEmail;
  final String donorPhone;
  final bool confirmCondition;

  InKindDonation({
    required this.needId,
    required this.orphanageName,
    required this.itemCategory,
    required this.itemDescription,
    required this.estimatedValue,
    required this.deliveryMethod,
    required this.donorName,
    required this.donorEmail,
    required this.donorPhone,
    required this.confirmCondition,
  });

  factory InKindDonation.fromJson(Map<String, dynamic> json) {
    return InKindDonation(
      needId: json['needId']?.toString() ?? '',
      orphanageName: json['orphanageName']?.toString() ?? '',
      itemCategory: json['itemCategory']?.toString() ?? '',
      itemDescription: json['itemDescription']?.toString() ?? '',
      estimatedValue: (json['estimatedValue'] != null)
          ? double.tryParse(json['estimatedValue'].toString()) ?? 0.0
          : 0.0,
      deliveryMethod: json['deliveryMethod']?.toString() ?? '',
      donorName: json['donorName']?.toString() ?? '',
      donorEmail: json['donorEmail']?.toString() ?? '',
      donorPhone: json['donorPhone']?.toString() ?? '',
      confirmCondition: json['confirmCondition'] == true,
    );
  }

  Map<String, dynamic> toJson() {
    return {
      "needId": needId.trim(),
      "orphanageName": orphanageName.trim(),
      "itemCategory": itemCategory.trim(),
      "itemDescription": itemDescription.trim(),
      "estimatedValue": estimatedValue,
      "deliveryMethod": deliveryMethod.trim(),
      "donorName": donorName.trim(),
      "donorEmail": donorEmail.trim(),
      "donorPhone": donorPhone.trim(),
      "confirmCondition": confirmCondition,
    };
  }
}
