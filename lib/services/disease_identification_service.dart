import 'dart:convert';
import 'dart:io';
import 'package:http/http.dart' as http;
import '../models/disease_result.dart';
import '../firebase_helper.dart';

/// Handles disease identification via Plant.id Health Assessment API
class DiseaseIdentificationService {
  static const String _apiKey = 'pJAMZLoXc32XwgbCSTdzeabZwxYFd10nz8V7xa68ntWpUigrY5';
  static const String _apiUrl = 'https://api.plant.id/v2/health_assessment';

  /// Identify diseases from image and return results
  static Future<List<DiseaseResult>> identifyDisease(File image) async {
    final url = Uri.parse(_apiUrl);
    final request = http.MultipartRequest('POST', url)
      ..headers['Api-Key'] = _apiKey
      ..fields['disease_details'] = jsonEncode([
        'description',
        'treatment',
        'classification',
        'common_names',
        'cause',
        'language',
        'symptoms'
      ])
      ..fields['language'] = 'fr'
      ..files.add(await http.MultipartFile.fromPath('images', image.path));

    final response = await request.send();
    final responseData = await http.Response.fromStream(response);

    if (response.statusCode != 200) {
      final Map<String, dynamic> errorData = json.decode(responseData.body);
      throw Exception('Disease API Error: ${errorData['message'] ?? 'Unknown'}');
    }

    final Map<String, dynamic> data = json.decode(responseData.body);
    return _processDiseases(data, image);
  }

  /// Process API response and convert to DiseaseResult objects
  static List<DiseaseResult> _processDiseases(
    Map<String, dynamic> data,
    File imageFile,
  ) {
    List<DiseaseResult> tempSymptoms = [];

    if (!data.containsKey('health_assessment') ||
        !data['health_assessment'].containsKey('diseases')) {
      return tempSymptoms;
    }

    final diseases = data['health_assessment']['diseases'] as List<dynamic>;

    if (diseases.isNotEmpty) {
      for (var disease in diseases) {
        final details = disease['disease_details'] ?? {};
        final name = disease['name'] ?? 'Maladie inconnue';
        final probability = (disease['probability'] ?? 0.0) * 100;

        // Symptoms
        List<String> symptoms = _extractSymptoms(details);

        // Treatments
        List<String> treatments = _extractTreatments(details);

        // Precautions (prevention)
        List<String> precautions = _extractPrecautions(details);

        tempSymptoms.add(DiseaseResult(
          name: name,
          probability: probability,
          symptoms: symptoms,
          treatments: treatments,
          precautions: precautions,
        ));
      }
    }

    _getRegionAndSave(tempSymptoms, imageFile);
    return tempSymptoms;
  }

  static List<String> _extractSymptoms(Map<String, dynamic> details) {
    List<String> symptoms = [];
    if (details['symptoms'] is List) {
      symptoms = List<String>.from(details['symptoms']);
    } else if (details['symptoms'] is String) {
      symptoms = [details['symptoms']];
    }
    return symptoms;
  }

  static List<String> _extractTreatments(Map<String, dynamic> details) {
    List<String> treatments = [];
    if (details['treatment'] is Map) {
      final t = details['treatment'] as Map<String, dynamic>;
      t.forEach((type, list) {
        if (list is List) {
          for (var item in list) {
            if (item is String && item.isNotEmpty) {
              final prefix = type[0].toUpperCase() + type.substring(1);
              treatments.add('$prefix: $item');
            }
          }
        }
      });
    } else if (details['treatment'] is String) {
      treatments = ['Traitement: ${details['treatment']}'];
    }
    return treatments;
  }

  static List<String> _extractPrecautions(Map<String, dynamic> details) {
    List<String> precautions = [];
    if (details['treatment'] is Map) {
      final t = details['treatment'] as Map<String, dynamic>;
      if (t.containsKey('prevention') && t['prevention'] is List) {
        precautions = List<String>.from(t['prevention']);
      }
    }
    return precautions;
  }

  static Future<void> _getRegionAndSave(
    List<DiseaseResult> diseases,
    File imageFile,
  ) async {
    String region = "Inconnue";
    try {
      region = await FirebaseHelper().getRegion();
    } catch (_) {}

    if (diseases.isNotEmpty) {
      // Garder uniquement la maladie avec le taux de confiance le plus élevé
      final top = diseases.reduce(
        (a, b) => a.probability >= b.probability ? a : b,
      );
      await FirebaseHelper.insertSearch(
        PlantSearch(
          id: '',
          dateTime: DateTime.now().toIso8601String(),
          plantName: top.name,
          isHealthy: false,
          imageUrl: imageFile.path,
          symptoms: top.symptoms.join(', '),
          precautions: top.precautions.join(', '),
          solutions: top.treatments.join(', '),
          region: region,
        ),
      );
    } else {
      // No diseases found - plant is healthy
      await FirebaseHelper.insertSearch(
        PlantSearch(
          id: '',
          dateTime: DateTime.now().toIso8601String(),
          plantName: 'Plante saine',
          isHealthy: true,
          imageUrl: imageFile.path,
          symptoms: '',
          precautions: '',
          solutions: '',
          region: region,
        ),
      );
    }
  }
}
