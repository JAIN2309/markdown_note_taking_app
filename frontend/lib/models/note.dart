class Note {
  final String id;
  final String title;
  final String content;
  final List<String> tags;
  final DateTime lastModified;

  Note({
    required this.id,
    required this.title,
    required this.content,
    required this.tags,
    required this.lastModified,
  });

  Note copyWith({
    String? id,
    String? title,
    String? content,
    List<String>? tags,
    DateTime? lastModified,
  }) {
    return Note(
      id: id ?? this.id,
      title: title ?? this.title,
      content: content ?? this.content,
      tags: tags ?? this.tags,
      lastModified: lastModified ?? this.lastModified,
    );
  }

  factory Note.fromJson(Map<String, dynamic> json) {
    return Note(
      id: json['id'] as String,
      title: json['title'] as String,
      content: json['content'] as String,
      tags: List<String>.from(json['tags'] ?? []),
      lastModified: DateTime.parse(json['lastModified'] as String),
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'id': id,
      'title': title,
      'content': content,
      'tags': tags,
      'lastModified': lastModified.toIso8601String(),
    };
  }
}
