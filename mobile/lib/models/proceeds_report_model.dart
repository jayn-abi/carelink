class ProceedsReport {
  final MonthlySummary monthlySummary;
  final List<DonationBreakdown> donationBreakdown;

  ProceedsReport({
    required this.monthlySummary,
    required this.donationBreakdown,
  });

  factory ProceedsReport.fromJson(Map<String, dynamic> json) {
    return ProceedsReport(
      monthlySummary: MonthlySummary.fromJson(json['monthlySummary']),
      donationBreakdown: (json['donationBreakdown'] as List<dynamic>? ?? [])
          .map((e) => DonationBreakdown.fromJson(e))
          .toList(),
    );
  }
}

class MonthlySummary {
  final double totalDonations;
  final int donorCount;
  final int needsFulfilled;
  final int needsTotal;
  final int inKindItemsCount;

  MonthlySummary({
    required this.totalDonations,
    required this.donorCount,
    required this.needsFulfilled,
    required this.needsTotal,
    required this.inKindItemsCount,
  });

  factory MonthlySummary.fromJson(Map<String, dynamic> json) {
    return MonthlySummary(
      totalDonations: _toDouble(json['totalDonations']),
      donorCount: json['donorCount'] ?? 0,
      needsFulfilled: json['needsFulfilled'] ?? 0,
      needsTotal: json['needsTotal'] ?? 0,
      inKindItemsCount: json['inKindItemsCount'] ?? 0,
    );
  }
}

class DonationBreakdown {
  final String label;
  final double amount;
  final double max;

  DonationBreakdown({
    required this.label,
    required this.amount,
    required this.max,
  });

  factory DonationBreakdown.fromJson(Map<String, dynamic> json) {
    return DonationBreakdown(
      label: json['label'] ?? '',
      amount: _toDouble(json['amount']),
      max: _toDouble(json['max']),
    );
  }
}


double _toDouble(dynamic value) {
  if (value == null) return 0.0;
  if (value is int) return value.toDouble();
  if (value is double) return value;
  if (value is String) return double.tryParse(value) ?? 0.0;
  return 0.0;
}
