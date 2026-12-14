class Book {
  const Book({
    required this.id,
    required this.title,
    required this.authors,
    required this.editionCount,
    this.firstPublishYear,
    this.coverId,
    this.subjects = const [],
  });

  final String id;
  final String title;
  final List<String> authors;
  final int editionCount;

  final int? firstPublishYear;
  final int? coverId;
  final List<String> subjects;

  String get authorText =>
      authors.isEmpty ? 'Penulis tidak diketahui' : authors.join(', ');

  String get yearText => firstPublishYear?.toString() ?? '-';

  String coverUrl({String size = 'M'}) =>
      coverId == null ? '' : 'https://covers.openlibrary.org/b/id/$coverId-$size.jpg';

  factory Book.fromJson(Map<String, dynamic> json) {
    final key = json['key'] as String? ?? '';
    return Book(
      id: key.replaceFirst('/works/', ''),
      title: json['title'] as String? ?? 'Tanpa judul',
      authors: List<String>.from(json['author_name'] as List? ?? const []),
      editionCount: json['edition_count'] as int? ?? 0,
      firstPublishYear: json['first_publish_year'] as int?,
      coverId: json['cover_i'] as int?,
      subjects: List<String>.from(json['subject'] as List? ?? const [])
          .take(8)
          .toList(),
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'key': '/works/$id',
      'title': title,
      'author_name': authors,
      'edition_count': editionCount,
      'first_publish_year': firstPublishYear,
      'cover_i': coverId,
      'subject': subjects,
    };
  }
}
