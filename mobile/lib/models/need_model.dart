class Need {
  final String id;
  final String title;
  final String description;
  final String category;
  final bool isFulfilled;
  final bool isUrgent;
  final String orphanageName;   // ✅ only keep name
  final double amountReceived;
  final double targetAmount;
  final List<String> donations;

  Need({
    required this.id,
    required this.title,
    required this.description,
    required this.category,
    required this.isFulfilled,
    required this.isUrgent,
    required this.orphanageName,
    required this.amountReceived,
    required this.targetAmount,
    required this.donations,
  });

  factory Need.fromJson(Map<String, dynamic> json) {
    return Need(
      id: json['_id'] ?? '',
      title: json['title'] ?? '',
      description: json['description'] ?? '',
      category: json['category'] ?? '',
      isFulfilled: json['isFulfilled'] ?? false,
      isUrgent: json['isUrgent'] ?? false,
      orphanageName: json['orphanageName'] ?? '',   // ✅ remove orphanageId
      amountReceived: (json['amountReceived'] ?? 0).toDouble(),
      targetAmount: (json['targetAmount'] ?? 0).toDouble(),
      donations: (json['donations'] as List<dynamic>? ?? [])
          .map((e) => e.toString())
          .toList(),
    );
  }

  Map<String, dynamic> toJson() {
    return {
      "title": title,
      "description": description,
      "category": category,
      "isFulfilled": isFulfilled,
      "isUrgent": isUrgent,
      "orphanageName": orphanageName,   // ✅ only send name
      "amountReceived": amountReceived,
      "targetAmount": targetAmount,
      "donations": donations,
    };
  }
}
