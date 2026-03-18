class Volunteer {
  final String id;
  final String title;
  final String orphanageName;
  final String description;
  final String category;
  final DateTime date; // ✅ changed from startTime → date
  final String duration; // ✅ string (ex: "2 weeks")
  final String location;
  final List<String> skills;
  final int volunteersNeeded;
  final int volunteersJoined; // ✅ comes from backend now
  final String? imageUrl;

  Volunteer({
    required this.id,
    required this.title,
    required this.orphanageName,
    required this.description,
    required this.category,
    required this.date,
    required this.duration,
    required this.location,
    required this.skills,
    required this.volunteersNeeded,
    required this.volunteersJoined,
    this.imageUrl,
  });

  factory Volunteer.fromJson(Map<String, dynamic> json) {
    return Volunteer(
      id: json['_id'] ?? '',
      title: json['title'] ?? 'Untitled',
      orphanageName: json['orphanageName'] ?? 'Unknown Orphanage',
      description: json['description'] ?? 'No description provided.',
      category: json['category'] ?? 'Uncategorized',

      // ✅ backend returns ISO date string
      date: json['date'] != null
          ? DateTime.tryParse(json['date']) ?? DateTime.now()
          : DateTime.now(),

      // ✅ backend returns string duration like "2 weeks"
      duration: json['duration'] ?? "N/A",

      location: json['location'] ?? 'Not specified',
      skills: List<String>.from(json['skills'] ?? []),
      volunteersNeeded: json['volunteersNeeded'] ?? 0,

      // ✅ backend now includes volunteersJoined
      volunteersJoined: json['volunteersJoined'] ?? 0,

      imageUrl: json['imageUrl'],
    );
  }

  Map<String, dynamic> toJson() {
    return {
      "_id": id,
      "title": title,
      "orphanageName": orphanageName,
      "description": description,
      "category": category,
      "date": date.toIso8601String(),
      "duration": duration,
      "location": location,
      "skills": skills,
      "volunteersNeeded": volunteersNeeded,
      "volunteersJoined": volunteersJoined,
      "imageUrl": imageUrl,
    };
  }

  /// ✅ Helper to display formatted date (MMM dd, yyyy)
  String get formattedDate {
    return "${date.year}-${date.month.toString().padLeft(2, '0')}-${date.day.toString().padLeft(2, '0')}";
  }
}
