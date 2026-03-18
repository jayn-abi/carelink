import 'package:intl/intl.dart';

class VolunteerApplication {
  final String id;
  final String volunteerId;
  final String userId;
  final String name;
  final List<String> skills;
  final DateTime availability;
  final String motivation;
  final String? additionalInfo;
  final bool agreedToTerms;
  final DateTime createdAt;

  VolunteerApplication({
    required this.id,
    required this.volunteerId,
    required this.userId,
    required this.name,
    required this.skills,
    required this.availability,
    required this.motivation,
    this.additionalInfo,
    required this.agreedToTerms,
    required this.createdAt,
  });

  factory VolunteerApplication.fromJson(Map<String, dynamic> json) {
    return VolunteerApplication(
      id: json['_id']?.toString() ?? '',
      volunteerId: json['volunteerId']?.toString() ?? '',
      userId: json['userId'] ?? '',
      name: json['name'] ?? '',
      skills: List<String>.from(json['skills'] ?? []),
      availability: json['availability'] != null
          ? DateTime.tryParse(json['availability']) ?? DateTime.now()
          : DateTime.now(),
      motivation: json['motivation'] ?? '',
      additionalInfo: json['additionalInfo'],
      agreedToTerms: json['agreedToTerms'] ?? false,
      createdAt: json['createdAt'] != null
          ? DateTime.tryParse(json['createdAt']) ?? DateTime.now()
          : DateTime.now(),
    );
  }

  Map<String, dynamic> toJson() {
    return {
      "volunteerId": volunteerId,
      "userId": userId,
      "name": name,
      "skills": skills,
      "availability": DateFormat("yyyy-MM-dd").format(availability),
      "motivation": motivation,
      "additionalInfo": additionalInfo ?? "",
      "agreedToTerms": agreedToTerms,
    };
  }

  String get formattedAvailability {
    return DateFormat("MMM dd, yyyy").format(availability);
  }

  String get formattedCreatedAt {
    return DateFormat("MMM dd, yyyy").format(createdAt);
  }
}
