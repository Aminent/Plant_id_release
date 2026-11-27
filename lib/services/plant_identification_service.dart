import 'dart:convert';
import 'dart:io';
import 'package:geolocator/geolocator.dart';
import 'package:http/http.dart' as http;
import '../constants/app_constants.dart';
import '../models/plant_suggestion.dart';
import '../firebase_helper.dart';

/// Handles plant identification via Plant.id API
class PlantIdentificationService {
  /// Identify plant from image and return suggestions
  static Future<List<PlantSuggestion>> identifyPlant(
    File image,
    Position? location,
  ) async {
    final url = Uri.parse(AppConstants.PLANT_IDENTIFY_URL);
    final request = http.MultipartRequest('POST', url)
      ..headers['Api-Key'] = AppConstants.PLANT_ID_API_KEY
      ..fields['organs'] = jsonEncode(AppConstants.PLANT_ORGANS)
      ..fields['health'] = AppConstants.PLANT_HEALTH
      ..fields['language'] = AppConstants.PLANT_LANGUAGE
      ..fields['images'] = jsonEncode(['all'])
      ..fields['similar_images'] = 'true'
      ..fields['details'] = jsonEncode(AppConstants.PLANT_DETAILS);

    // Add the image file to the request
    final httpImage = await http.MultipartFile.fromPath('images', image.path);
    request.files.add(httpImage);

    final streamedResponse = await request.send();
    final responseData = await http.Response.fromStream(streamedResponse);

    if (responseData.statusCode != 200) {
      throw Exception('API Error: ${responseData.statusCode}');
    }

    final Map<String, dynamic> data;
    try {
      data = json.decode(responseData.body);
    } catch (_) {
      throw Exception('Error parsing API response');
    }

    return _processSuggestions(data, image);
  }

  /// Process API response and convert to PlantSuggestion objects
  static List<PlantSuggestion> _processSuggestions(
    Map<String, dynamic> data,
    File imageFile,
  ) {
    List<PlantSuggestion> tempSuggestions = [];

    if (!data.containsKey('suggestions') ||
        data['suggestions'] is! List ||
        (data['suggestions'] as List).isEmpty) {
      return tempSuggestions;
    }

    for (var suggestion in data['suggestions']) {
      final scientificName = suggestion['plant_name'] ?? 'Inconnu';
      final probability = (suggestion['probability'] ?? 0.0) * 100;

      // Extract common names
      List<String> commonNames = [];
      if (suggestion.containsKey('plant_details') &&
          suggestion['plant_details'].containsKey('common_names') &&
          suggestion['plant_details']['common_names'] is List) {
        commonNames = List<String>.from(suggestion['plant_details']['common_names']);
      }

      // Extract description
      String description = _extractDescription(suggestion);

      // Extract taxonomy
      Map<String, String> taxonomy = _extractTaxonomy(suggestion);

      // Extract cultivation info
      Map<String, dynamic> cultivation = _extractCultivation(suggestion);

      // Extract watering needs
      String watering = _extractWatering(suggestion);

      // Extract edible parts
      List<String> edibleParts = _extractEdibleParts(suggestion);

      // Extract hardiness zones
      String hardiness = _extractHardiness(suggestion);

      // Extract toxicity information
      String toxicity = _extractToxicity(suggestion);

      // Extract growth information
      Map<String, dynamic> growthInfo = _extractGrowthInfo(suggestion);

      // Get plant images
      List<String> plantImages = _extractPlantImages(suggestion);

      // Get image URL
      String imageUrl = plantImages.isNotEmpty ? plantImages[0] : '';
      if (imageUrl.isEmpty) {
        imageUrl = 'https://picsum.photos/seed/${scientificName.replaceAll(' ', '')}/200';
      }

      // Extract wiki care instructions
      String wikiCareInstructions = _extractWikiCareInstructions(suggestion);

      // Extract cultivation details
      Map<String, dynamic> cultivationDetails =
          _extractCultivationDetails(suggestion);

      tempSuggestions.add(PlantSuggestion(
        name: scientificName,
        probability: probability,
        imageUrl: imageUrl,
        plantImages: plantImages,
        commonNames: commonNames,
        description: description,
        taxonomy: taxonomy,
        cultivation: cultivation,
        watering: watering,
        edibleParts: edibleParts,
        hardiness: hardiness,
        toxicity: toxicity,
        growth: growthInfo,
        wikiCareInstructions: wikiCareInstructions,
        cultivationDetails: cultivationDetails,
      ));
    }

    // Save to database if we have suggestions
    if (tempSuggestions.isNotEmpty) {
      _savePlantSuggestions(tempSuggestions, imageFile);
    }

    return tempSuggestions;
  }

  static String _extractDescription(Map<String, dynamic> suggestion) {
    String description = '';
    if (suggestion.containsKey('plant_details')) {
      var details = suggestion['plant_details'];

      // Try wiki description first
      if (details.containsKey('wiki_description') &&
          details['wiki_description'] is Map &&
          details['wiki_description'].containsKey('value')) {
        description = details['wiki_description']['value'];
      }
      // Then try regular description
      else if (details.containsKey('description') &&
          details['description'] is Map &&
          details['description'].containsKey('value')) {
        description = details['description']['value'];
      }
    }
    return description;
  }

  static Map<String, String> _extractTaxonomy(Map<String, dynamic> suggestion) {
    Map<String, String> taxonomy = {};
    if (suggestion.containsKey('plant_details') &&
        suggestion['plant_details'].containsKey('taxonomy')) {
      final taxonomyData = suggestion['plant_details']['taxonomy'];
      if (taxonomyData is Map) {
        taxonomyData.forEach((key, value) {
          if (value is String) taxonomy[key] = value;
        });
      }
    }
    return taxonomy;
  }

  static Map<String, dynamic> _extractCultivation(
      Map<String, dynamic> suggestion) {
    Map<String, dynamic> cultivation = {};
    if (suggestion.containsKey('plant_details') &&
        suggestion['plant_details'].containsKey('cultivation') &&
        suggestion['plant_details']['cultivation'] is Map) {
      suggestion['plant_details']['cultivation'].forEach((key, value) {
        cultivation[key] = value;
      });
    }
    return cultivation;
  }

  static String _extractWatering(Map<String, dynamic> suggestion) {
    if (suggestion.containsKey('plant_details') &&
        suggestion['plant_details'].containsKey('watering')) {
      return suggestion['plant_details']['watering'] ?? '';
    }
    return '';
  }

  static List<String> _extractEdibleParts(Map<String, dynamic> suggestion) {
    if (suggestion.containsKey('plant_details') &&
        suggestion['plant_details'].containsKey('edible_parts') &&
        suggestion['plant_details']['edible_parts'] is List) {
      return List<String>.from(suggestion['plant_details']['edible_parts']);
    }
    return [];
  }

  static String _extractHardiness(Map<String, dynamic> suggestion) {
    String hardiness = '';
    if (suggestion.containsKey('plant_details') &&
        suggestion['plant_details'].containsKey('hardiness')) {
      var hardinessData = suggestion['plant_details']['hardiness'];
      if (hardinessData is Map &&
          hardinessData.containsKey('min') &&
          hardinessData.containsKey('max')) {
        hardiness = 'Zone ${hardinessData['min']} à ${hardinessData['max']}';
      } else if (hardinessData is String) {
        hardiness = hardinessData;
      }
    }
    return hardiness;
  }

  static String _extractToxicity(Map<String, dynamic> suggestion) {
    String toxicity = '';
    if (suggestion.containsKey('plant_details') &&
        suggestion['plant_details'].containsKey('toxicity')) {
      var toxicityData = suggestion['plant_details']['toxicity'];
      if (toxicityData is String) {
        toxicity = toxicityData;
      } else if (toxicityData is Map && toxicityData.containsKey('value')) {
        toxicity = toxicityData['value'];
      }
    }
    return toxicity;
  }

  static Map<String, dynamic> _extractGrowthInfo(
      Map<String, dynamic> suggestion) {
    Map<String, dynamic> growthInfo = {};
    var details = suggestion.containsKey('plant_details')
        ? suggestion['plant_details']
        : {};

    if (details.containsKey('growth_form')) {
      growthInfo['form'] = details['growth_form'];
    }
    if (details.containsKey('growth_habit')) {
      growthInfo['habit'] = details['growth_habit'];
    }
    if (details.containsKey('growth_rate')) {
      growthInfo['rate'] = details['growth_rate'];
    }

    return growthInfo;
  }

  static List<String> _extractPlantImages(Map<String, dynamic> suggestion) {
    List<String> plantImages = [];

    // Get similar images from the API
    if (suggestion.containsKey('similar_images') &&
        suggestion['similar_images'] is List &&
        suggestion['similar_images'].isNotEmpty) {
      plantImages.addAll(
        suggestion['similar_images']
            .where((img) => img['url'] != null && img['url'].toString().isNotEmpty)
            .map<String>((img) => img['url'].toString())
            .take(5)
            .toList(),
      );
    }

    // Then try to get images from plant details
    if (suggestion.containsKey('plant_details')) {
      // Try to get images array first
      if (suggestion['plant_details'].containsKey('images') &&
          suggestion['plant_details']['images'] is List) {
        plantImages.addAll(
          suggestion['plant_details']['images']
              .where((img) => img != null && img['value'] != null)
              .map<String>((img) => img['value'].toString())
              .take(5)
              .toList(),
        );
      }

      // Then try the main image if we still don't have enough
      if (plantImages.isEmpty &&
          suggestion['plant_details'].containsKey('image') &&
          suggestion['plant_details']['image'] is Map &&
          suggestion['plant_details']['image'].containsKey('value')) {
        plantImages.add(suggestion['plant_details']['image']['value']);
      }
    }

    // If we still have no images, check for scientific sources
    if (plantImages.isEmpty &&
        suggestion.containsKey('scientific_images') &&
        suggestion['scientific_images'] is List) {
      plantImages.addAll(
        suggestion['scientific_images']
            .where((img) => img['url'] != null)
            .map<String>((img) => img['url'].toString())
            .take(5)
            .toList(),
      );
    }

    return plantImages;
  }

  static String _extractWikiCareInstructions(Map<String, dynamic> suggestion) {
    if (suggestion.containsKey('plant_details') &&
        suggestion['plant_details'].containsKey('wiki_description') &&
        suggestion['plant_details']['wiki_description'] is Map) {
      var wikiDesc = suggestion['plant_details']['wiki_description'];
      if (wikiDesc.containsKey('value')) {
        return wikiDesc['value'];
      }
    }
    return '';
  }

  static Map<String, dynamic> _extractCultivationDetails(
      Map<String, dynamic> suggestion) {
    if (suggestion.containsKey('plant_details') &&
        suggestion['plant_details'].containsKey('cultivation')) {
      return suggestion['plant_details']['cultivation'];
    }
    return {};
  }

  /// Save identified plants to Firebase
  static void _savePlantSuggestions(
    List<PlantSuggestion> suggestions,
    File imageFile,
  ) {
    if (suggestions.isEmpty) return;

    FirebaseHelper.insertSearch(
      PlantSearch(
        dateTime: DateTime.now().toString(),
        plantName: suggestions[0].name,
        isHealthy: true,
        imageUrl: imageFile.path,
        symptoms: '',
        precautions: suggestions[0].toxicity,
        solutions: suggestions[0].description,
        id: '',
      ),
    ).catchError((_) {});
  }
}
