class BookItem {
  final String id;
  final String title;
  final String author;
  final String? coverUrl;
  final int? firstPublishYear;
  final bool isSample;

  const BookItem({
    required this.id,
    required this.title,
    required this.author,
    this.coverUrl,
    this.firstPublishYear,
    this.isSample = false,
  });

  Map<String, dynamic> toJson() => {
    'id': id,
    'title': title,
    'author': author,
    'coverUrl': coverUrl,
    'firstPublishYear': firstPublishYear,
    'isSample': isSample,
  };

  factory BookItem.fromJson(Map<String, dynamic> json) {
    return BookItem(
      id: json['id'] as String,
      title: json['title'] as String,
      author: json['author'] as String,
      coverUrl: json['coverUrl'] as String?,
      firstPublishYear: json['firstPublishYear'] as int?,
      isSample: (json['isSample'] as bool?) ?? false,
    );
  }

  factory BookItem.fromOpenLibraryDoc(Map<String, dynamic> doc) {
    final key =
        (doc['key'] as String?) ??
        'ol_${doc['title']}_${doc['first_publish_year']}';
    final title = (doc['title'] as String?)?.trim();
    final authors = doc['author_name'] as List<dynamic>?;
    final author = (authors != null && authors.isNotEmpty)
        ? authors.first.toString()
        : 'Unknown Author';
    final coverId = doc['cover_i'];
    final coverUrl = coverId != null
        ? 'https://covers.openlibrary.org/b/id/$coverId-M.jpg'
        : null;
    final year = doc['first_publish_year'] is int
        ? doc['first_publish_year'] as int
        : null;

    return BookItem(
      id: key,
      title: (title == null || title.isEmpty) ? 'Untitled Book' : title,
      author: author,
      coverUrl: coverUrl,
      firstPublishYear: year,
      isSample: false,
    );
  }
}
