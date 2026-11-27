import 'package:flutter/material.dart';
import 'app_constants.dart';

class FormattingUtils {
  // Format taxonomy information
  static String formatTaxonomy(Map<String, dynamic> taxonomy) {
    List<String> result = [];
    for (var rank in AppConstants.TAXONOMIC_RANKS) {
      if (taxonomy.containsKey(rank) && taxonomy[rank] != null && taxonomy[rank].toString().isNotEmpty) {
        String value = taxonomy[rank];
        String formattedRank = rank[0].toUpperCase() + rank.substring(1);
        result.add('$formattedRank: $value');
      }
    }
    return result.join('\n');
  }

  // Format growth information
  static String formatGrowthInfo(Map<String, dynamic> growth) {
    List<String> result = [];
    if (growth.containsKey('form') && growth['form'] != null) {
      result.add('Forme: ${growth['form']}');
    }
    if (growth.containsKey('habit') && growth['habit'] != null) {
      result.add('Habitude: ${growth['habit']}');
    }
    if (growth.containsKey('rate') && growth['rate'] != null) {
      result.add('Taux: ${growth['rate']}');
    }
    return result.join('\n');
  }

  // Format cultivation key
  static String formatCultivationKey(String key) {
    String formatted = key
        .replaceAllMapped(RegExp(r'_([a-z])'), (match) => ' ${match.group(1)!.toUpperCase()}')
        .replaceAllMapped(RegExp(r'([a-z])([A-Z])'), (match) => '${match.group(1)} ${match.group(2)}');

    if (formatted.isNotEmpty) {
      formatted = formatted[0].toUpperCase() + formatted.substring(1);
    }
    return formatted;
  }

  // Get appropriate icon for cultivation property
  static IconData getIconForCultivation(String key) {
    switch (key.toLowerCase()) {
      case 'light':
      case 'sunlight':
        return Icons.wb_sunny;
      case 'soil':
      case 'soil_nutriments':
        return Icons.landscape;
      case 'hardiness':
      case 'temperature':
        return Icons.thermostat;
      case 'propagation':
        return Icons.auto_awesome;
      case 'difficulty':
        return Icons.trending_up;
      case 'humidity':
        return Icons.water;
      case 'ph':
        return Icons.science;
      default:
        return Icons.eco;
    }
  }

  // Get icon for treatment type
  static IconData getIconForTreatmentType(String type) {
    switch (type) {
      case 'Biologique':
        return Icons.eco;
      case 'Chimique':
        return Icons.science;
      case 'Prévention':
        return Icons.health_and_safety;
      default:
        return Icons.healing;
    }
  }

  // Get color for treatment type
  static Color getColorForTreatmentType(String type) {
    switch (type) {
      case 'Biologique':
        return Colors.green;
      case 'Chimique':
        return Colors.blue;
      case 'Prévention':
        return Colors.orange;
      default:
        return Colors.purple;
    }
  }
}
