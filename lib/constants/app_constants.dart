class AppConstants {
  // API Configuration
  static const String PLANT_ID_API_KEY = 'pJAMZLoXc32XwgbCSTdzeabZwxYFd10nz8V7xa68ntWpUigrY5';
  static const String PLANT_IDENTIFY_URL = 'https://api.plant.id/v2/identify';

  // Image Configuration
  static const int MAX_WIDTH = 1920;
  static const int MAX_HEIGHT = 1080;

  // API Fields for Plant Identification
  static const List<String> PLANT_ORGANS = ['leaf', 'flower', 'fruit', 'bark', 'habit'];
  static const String PLANT_HEALTH = 'auto';
  static const String PLANT_LANGUAGE = 'fr';
  static const List<String> PLANT_DETAILS = [
    'common_names', 'url', 'description', 'taxonomy', 'rank', 'gbif_id',
    'edible_parts', 'watering', 'language', 'synonyms', 'cultivation',
    'wiki_description', 'wiki_care_instructions', 'image', 'images',
    'flower_color', 'leaf_color', 'growth_form', 'growth_habit',
    'growth_rate', 'toxicity', 'propagation_methods', 'hardiness',
    'soil_nutrient_requirements', 'wiki_taxonomy', 'wiki_distribution', 'wiki_uses'
  ];

  // Disease Assessment Fields
  static const List<String> DISEASE_DETAILS = [
    'description', 'treatment', 'classification', 'common_names',
    'cause', 'language', 'symptoms'
  ];

  // Taxonomic Ranks
  static const List<String> TAXONOMIC_RANKS = [
    'kingdom', 'phylum', 'class', 'order', 'family', 'genus', 'species'
  ];

}
