class PlaceDetails {
  final String placeId;
  final String formattedAddress;
  final double? lat;
  final double? lng;
  final String? street;
  final String? city;
  final String? state;
  final String? country;
  final String? postalCode;

  PlaceDetails({
    required this.placeId,
    required this.formattedAddress,
    this.lat,
    this.lng,
    this.street,
    this.city,
    this.state,
    this.country,
    this.postalCode,
  });

  factory PlaceDetails.fromMap(Map<String, dynamic> map) {
    return PlaceDetails(
      placeId: map['place_id'] ?? '',
      formattedAddress: map['formatted_address'] ?? '',
      lat: map['lat']?.toDouble(),
      lng: map['lng']?.toDouble(),
      street: map['street'],
      city: map['city'],
      state: map['state'],
      country: map['country'],
      postalCode: map['postal_code'],
    );
  }

  Map<String, dynamic> toMap() {
    return {
      'place_id': placeId,
      'formatted_address': formattedAddress,
      'lat': lat,
      'lng': lng,
      'street': street,
      'city': city,
      'state': state,
      'country': country,
      'postal_code': postalCode,
    };
  }

  @override
  String toString() {
    return 'PlaceDetails(placeId: $placeId, address: $formattedAddress, lat: $lat, lng: $lng)';
  }
}
