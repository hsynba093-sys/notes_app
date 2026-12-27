class Note {
  final String id;
  String title;
  String content;
  String category;
  String date;
  bool saved;
  bool loved;
  String? deletedDate;
  String? notifyAt; // وقت الإشعار (ISO8601) أو null

  Note({
    required this.id,
    required this.title,
    required this.content,
    this.category = 'general',
    required this.date,
    this.saved = false,
    this.loved = false,
    this.deletedDate,
    this.notifyAt,
  });

  Map<String, dynamic> toJson() => {
        'id': id,
        'title': title,
        'content': content,
        'category': category,
        'date': date,
        'saved': saved,
        'loved': loved,
        'deletedDate': deletedDate,
        'notifyAt': notifyAt,
      };

  factory Note.fromJson(Map<String, dynamic> j) => Note(
        id: j['id'],
        title: j['title'],
        content: j['content'] ?? '',
        category: j['category'] ?? 'general',
        date: j['date'],
        saved: j['saved'] ?? false,
        loved: j['loved'] ?? false,
        deletedDate: j['deletedDate'],
        notifyAt: j['notifyAt'],
      );
}
