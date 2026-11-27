import '../models/olive_disease.dart';
import '../models/plant_suggestion.dart';
import '../models/disease_result.dart';

class OliveFilterService {
  static const _oliveKeywords = [
    'olea', 'olivier', 'olive', 'oleaceae',
    'oleagineux', 'oleaginosa',
  ];

  /// Returns true if Plant.id identified the plant as an olive tree.
  static bool isOlive(PlantSuggestion suggestion) {
    final name = suggestion.name.toLowerCase();
    if (_oliveKeywords.any((k) => name.contains(k))) return true;

    for (final common in suggestion.commonNames) {
      if (_oliveKeywords.any((k) => common.toLowerCase().contains(k))) {
        return true;
      }
    }

    final taxonomy = suggestion.taxonomy;
    final family = taxonomy['family']?.toLowerCase() ?? '';
    if (family.contains('oleaceae')) return true;

    final genus = taxonomy['genus']?.toLowerCase() ?? '';
    if (genus.contains('olea')) return true;

    return false;
  }

  /// Matches a Plant.id disease name to an entry in the local olive disease DB.
  static OliveDisease? matchDisease(DiseaseResult result) {
    final name = result.name.toLowerCase();
    for (final disease in kOliveDiseases) {
      if (disease.aliases.any((alias) => name.contains(alias.toLowerCase()))) {
        return disease;
      }
      if (name.contains(disease.scientificName.split(' ').first.toLowerCase())) {
        return disease;
      }
    }
    return null;
  }

  /// Returns the top disease from the local DB if no Plant.id disease matches.
  static OliveDisease? guessFromSymptoms(List<String> symptoms) {
    if (symptoms.isEmpty) return null;
    final symptomsJoined = symptoms.join(' ').toLowerCase();
    OliveDisease? best;
    int bestScore = 0;
    for (final disease in kOliveDiseases) {
      int score = 0;
      for (final s in disease.symptoms) {
        final words = s.toLowerCase().split(' ');
        score += words.where((w) => w.length > 4 && symptomsJoined.contains(w)).length;
      }
      if (score > bestScore) {
        bestScore = score;
        best = disease;
      }
    }
    return bestScore >= 2 ? best : null;
  }
}
