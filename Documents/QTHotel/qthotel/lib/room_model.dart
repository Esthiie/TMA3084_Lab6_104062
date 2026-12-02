class HotelRoom {
  final String name;
  final String type;
  final String shortDescription;
  final String detailedDescription;
  final double pricePerNight;
  final String imageUrl;
  final List<String> includedFacilities;
  bool isExpanded;

  HotelRoom({
    required this.name,
    required this.type,
    required this.shortDescription,
    required this.detailedDescription,
    required this.pricePerNight,
    required this.imageUrl,
    required this.includedFacilities,
    this.isExpanded = false,
  });
}
