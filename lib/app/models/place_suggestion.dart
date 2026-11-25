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
    final suggestion = PlaceSuggestion(
      placeId: map['placeId'] ?? map['place_id'] ?? '',
      mainText: map['mainText'] ?? map['main_text'] ?? '',
      secondaryText: map['secondaryText'] ?? map['secondary_text'] ?? '',
    );
    print('[PlaceSuggestion] Parsed: ${suggestion.mainText} - ${suggestion.secondaryText}');
    return suggestion;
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
