class PlantSuggestion {
  final String name;
  final double probability;
  final String imageUrl;
  final List<String> plantImages;
  final List<String> commonNames;
  final String description;
  final Map<String, String> taxonomy;
  final Map<String, dynamic> cultivation;
  final String watering;
  final List<String> edibleParts;
  final String hardiness;
  final String toxicity;
  final Map<String, dynamic> growth;
  final String wikiCareInstructions;
  final Map<String, dynamic> cultivationDetails;

  PlantSuggestion({
    required this.name,
    required this.probability,
    required this.imageUrl,
    required this.plantImages,
    required this.commonNames,
    required this.description,
    required this.taxonomy,
    required this.cultivation,
    required this.watering,
    required this.edibleParts,
    required this.hardiness,
    required this.toxicity,
    required this.growth,
    required this.wikiCareInstructions,
    required this.cultivationDetails,
  });

}
