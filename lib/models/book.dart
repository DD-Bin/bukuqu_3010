/// Satu buku dari Open Library.
///
/// Pola model + factory fromJson diadaptasi dari Modul 8 Langkah A.3
/// (Recipe.fromJson). Field disesuaikan dengan respons endpoint
/// https://openlibrary.org/search.json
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

  /// Id karya di Open Library, misalnya "OL82563W".
  /// Di JSON nilainya "/works/OL82563W", awalan "/works/" dibuang.
  final String id;
  final String title;
  final List<String> authors;
  final int editionCount;

  /// Nullable karena tidak semua buku punya tahun terbit atau sampul.
  final int? firstPublishYear;
  final int? coverId;
  final List<String> subjects;

  /// Penulis dalam satu teks, misalnya "Andrea Hirata, Penulis Kedua".
  String get authorText =>
      authors.isEmpty ? 'Penulis tidak diketahui' : authors.join(', ');

  /// Tahun terbit dalam bentuk teks. Tanda "-" bila tidak diketahui.
  String get yearText => firstPublishYear?.toString() ?? '-';

  /// URL sampul dari Covers API Open Library. Ukuran: S (kecil), M, L (besar).
  /// String kosong berarti buku tidak punya sampul.
  String coverUrl({String size = 'M'}) =>
      coverId == null ? '' : 'https://covers.openlibrary.org/b/id/$coverId-$size.jpg';

  /// Membuat Book dari satu objek di dalam array "docs".
  /// Field yang tidak ada di JSON diberi nilai bawaan agar aplikasi tidak crash.
  factory Book.fromJson(Map<String, dynamic> json) {
    final key = json['key'] as String? ?? '';
    return Book(
      id: key.replaceFirst('/works/', ''),
      title: json['title'] as String? ?? 'Tanpa judul',
      // Array JSON terbaca sebagai List<dynamic>; diubah menjadi List<String>
      authors: List<String>.from(json['author_name'] as List? ?? const []),
      editionCount: json['edition_count'] as int? ?? 0,
      firstPublishYear: json['first_publish_year'] as int?,
      coverId: json['cover_i'] as int?,
      // Subjek bisa ratusan; cukup ambil 8 pertama untuk ditampilkan
      subjects: List<String>.from(json['subject'] as List? ?? const [])
          .take(8)
          .toList(),
    );
  }

  /// Kebalikan fromJson (pola Modul 9 Langkah B.2).
  /// Key sengaja SAMA dengan key dari API, sehingga data yang disimpan di
  /// database dapat dibaca kembali dengan Book.fromJson.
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
