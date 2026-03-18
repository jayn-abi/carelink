class OrphanagePost {
  final String id;
  final String title;
  final String content;   // ✅ matches backend field
  final String? imageUrl;
  final String orphanageName;
  final int likes;
  final List<String> comments;
  final DateTime createdAt;

  OrphanagePost({
    required this.id,
    required this.title,
    required this.content,
    this.imageUrl,
    required this.orphanageName,
    required this.likes,
    required this.comments,
    required this.createdAt,
  });

  factory OrphanagePost.fromJson(Map<String, dynamic> json) {
    return OrphanagePost(
      id: json['_id'] ?? '',
      title: json['title'] ?? '',
      content: json['content'] ?? '',   // ✅ fixed from description → content
      imageUrl: json['imageUrl'],
      orphanageName: json['orphanageName'] ?? '',
      likes: json['likes'] ?? 0,
      comments: (json['comments'] as List<dynamic>? ?? [])
          .map((e) => e.toString())
          .toList(),
      createdAt: DateTime.tryParse(json['createdAt'] ?? '') ?? DateTime.now(),
    );
  }

  Map<String, dynamic> toJson() {
    return {
      '_id': id,
      'title': title,
      'content': content,
      'imageUrl': imageUrl,
      'orphanageName': orphanageName,
      'likes': likes,
      'comments': comments,
      'createdAt': createdAt.toIso8601String(),
    };
  }
}
