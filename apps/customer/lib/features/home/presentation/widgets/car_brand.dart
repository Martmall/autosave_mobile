/// A car brand/manufacturer shown in the Top Brands row.
///
/// We don't fetch this from the backend — it's a curated UI list that
/// filters cars by `make` when tapped. Adding a new brand is a one-line
/// edit here plus an icon asset.
class CarBrand {
  const CarBrand({
    required this.id,
    required this.displayName,
    required this.searchTerm,
    required this.emoji,
  });

  final String id;
  final String displayName;

  /// Maps to the backend's `make` field — what we send as a search query.
  final String searchTerm;

  /// Emoji fallback before we ship real logo assets. Replace with
  /// Image.asset('assets/brands/$id.png') once logos are in place.
  final String emoji;

  static const all = <CarBrand>[
    CarBrand(id: 'toyota',   displayName: 'Toyota',   searchTerm: 'Toyota',   emoji: '🚗'),
    CarBrand(id: 'honda',    displayName: 'Honda',    searchTerm: 'Honda',    emoji: '🏁'),
    CarBrand(id: 'bmw',      displayName: 'BMW',      searchTerm: 'BMW',      emoji: '🔷'),
    CarBrand(id: 'mercedes', displayName: 'Mercedes', searchTerm: 'Mercedes', emoji: '⭐'),
    CarBrand(id: 'tesla',    displayName: 'Tesla',    searchTerm: 'Tesla',    emoji: '⚡'),
    CarBrand(id: 'lexus',    displayName: 'Lexus',    searchTerm: 'Lexus',    emoji: '💎'),
    CarBrand(id: 'ford',     displayName: 'Ford',     searchTerm: 'Ford',     emoji: '🏎️'),
    CarBrand(id: 'hyundai',  displayName: 'Hyundai',  searchTerm: 'Hyundai',  emoji: '🚘'),
  ];
}
