/// A verifiable reference behind a cultural entry's facts.
/// CALIVA only publishes information backed by at least one of these;
/// entries/sections without a source are shown as unavailable in the UI.
class CulturalSource {
  const CulturalSource({
    required this.title,
    required this.publisher,
    required this.url,
  });

  /// Article/page title, e.g. "Diwali | Britannica".
  final String title;

  /// Publisher, e.g. "Encyclopaedia Britannica".
  final String publisher;

  /// Canonical page URL (verified to exist when the entry was added).
  final String url;

  Map<String, dynamic> toJson() => {
    'title': title,
    'publisher': publisher,
    'url': url,
  };

  factory CulturalSource.fromJson(Map<String, dynamic> json) {
    return CulturalSource(
      title: json['title'] as String? ?? '',
      publisher: json['publisher'] as String? ?? '',
      url: json['url'] as String? ?? '',
    );
  }

  @override
  bool operator ==(Object other) =>
      other is CulturalSource &&
      other.title == title &&
      other.publisher == publisher &&
      other.url == url;

  @override
  int get hashCode => Object.hash(title, publisher, url);
}
