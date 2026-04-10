class GraphqlDocuments {
  GraphqlDocuments._();

  static const String featuredTechnicians = r'''
query FeaturedTechnicians($lat: Float!, $lng: Float!, $limit: Int) {
  featuredTechnicians(lat: $lat, lng: $lng, limit: $limit) {
    id
    fullName
    specialization
    rating
    profileImage
    distanceKm
    hourlyRate
  }
}
''';
}

