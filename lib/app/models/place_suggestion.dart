class PlaceSuggestion {
  final String placeId;
  final String mainText;
  final String secondaryText;

  PlaceSuggestion({
    required this.placeId,
    required this.mainText,
    required this.secondaryText,
  });

  factory PlaceSuggestion.fromMap(Map<String, dynamic> map) {
    return PlaceSuggestion(
      placeId: map['place_id'] ?? '',
      mainText: map['main_text'] ?? '',
      secondaryText: map['secondary_text'] ?? '',
    );
  }

  Map<String, dynamic> toMap() {
    return {
      'place_id': placeId,
      'main_text': mainText,
      'secondary_text': secondaryText,
    };
  }

  @override
  String toString() {
    return 'PlaceSuggestion(placeId: $placeId, mainText: $mainText, secondaryText: $secondaryText)';
  }
}
