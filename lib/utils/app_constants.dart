class AppConstants {
  static const String appName = 'Plant Disease Identification';
  static const String version = '1.0.0';
  
  // API endpoints
  static const String plantIdentificationApi = 'https://api.plant.id/v2/identify';
  static const String diseaseIdentificationApi = 'https://api.plant.id/v2/health_assessment';
  
  // Storage keys
  static const String historyKey = 'plant_history';
  static const String themeKey = 'theme_mode';
  static const String locationKey = 'location_preference';
  
  // UI constants
  static const double defaultPadding = 16.0;
  static const double borderRadius = 12.0;
  static const double imageQuality = 0.8;
  static const int maxImageWidth = 1920;
  static const int maxImageHeight = 1080;
  
  // Animation durations
  static const int loadingAnimationDuration = 2000;
  static const int dialogAnimationDuration = 300;
  
  // Error messages
  static const String networkError = 'Erreur de connexion. Veuillez vérifier votre réseau.';
  static const String imageError = 'Erreur lors du traitement de l\'image.';
  static const String locationError = 'Impossible d\'obtenir votre position.';
  static const String permissionError = 'Permission requise pour cette fonctionnalité.';
  
  // Taxonomic ranks
  static const List<String> TAXONOMIC_RANKS = [
    'kingdom',
    'clade',
    'division',
    'class',
    'order',
    'family',
    'genus',
    'species',
  ];
}
