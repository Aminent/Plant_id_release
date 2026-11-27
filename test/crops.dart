/*
Future<void> _identifyCropDisease() async {
  if (_image == null) {
    _showSnackbar('Veuillez d\'abord sélectionner une image');
    return;
  }

  setState(() {
    _isLoading = true;
    _plantSuggestions.clear();
    _diseaseSymptoms.clear();
  });

  final apiKey = 'CdKjA32dJsxir1HGH8PjUqJmJsr6CQybW2BlQcVhOZin2LXgm3';
  final url = Uri.parse('https://api.plant.id/v2/identify');


  try {
    // Convert image to base64
    List<int> imageBytes = await _image!.readAsBytes();
    String base64Image = base64Encode(imageBytes);

    // Prepare request body
    final Map<String, dynamic> requestBody = {
      'images': [base64Image],
      'modifiers': ['crops_fast'],
      'health': 'auto',
      'language': 'fr',
      'plant_details': [
        'common_names',
        'wiki_description',
        'taxonomy',
        'edible_parts',
        'cultivation',
        'disease_details',
        'treatment'
      ],
    };

    // Add logging to see the request being sent
    print('Sending request to crop API with image size: ${imageBytes.length} bytes');

    // Make the API request
    final response = await http.post(
      url,
      headers: {
        'Content-Type': 'application/json',
        'Api-Key': apiKey,
      },
      body: jsonEncode(requestBody),
    );

    // Print full response for debugging
    print('Crop API response status code: ${response.statusCode}');
    print('Crop API response body: ${response.body}');

    if (response.statusCode != 200) {
      final Map<String, dynamic> errorData = json.decode(response.body);
      print('API error: ${errorData['message'] ?? 'Unknown error'}');
      _showSnackbar('Erreur API: ${errorData['message'] ?? 'Erreur inconnue'}');
      return;
    }

    // Parse the response body
    final Map<String, dynamic> data;
    try {
      data = json.decode(response.body);
    } catch (e) {
      print('Error parsing API response: $e');
      _showSnackbar('Erreur de format de réponse API');
      return;
    }

    // This line was missing proper null checking
    if (data == null) {
      _showSnackbar('Réponse API vide');
      return;
    }

    print('Crop identification response: $data'); // For debugging

    List<Map<String, dynamic>> tempSymptoms = [];

    // Process crop disease information - added more robust null checking
    if (data.containsKey('result') &&
        data['result'] != null &&
        data['result'] is Map<String, dynamic> &&
        data['result'].containsKey('classification') &&
        data['result']['classification'] != null &&
        data['result']['classification'].containsKey('suggestions')) {

      final suggestions = data['result']['classification']['suggestions'] as List<dynamic>;

      if (suggestions.isNotEmpty) {
        for (var suggestion in suggestions) {
          if (suggestion is! Map<String, dynamic>) continue;

          final cropName = suggestion['name'] ?? 'Culture inconnue';
          final probability = (suggestion['probability'] ?? 0.0) * 100;

          // Extract diseases if available
          List<Map<String, dynamic>> diseases = [];
          if (suggestion.containsKey('diseases') &&
              suggestion['diseases'] != null &&
              suggestion['diseases'] is List) {
            for (var disease in suggestion['diseases']) {
              if (disease is! Map<String, dynamic>) continue;

              final diseaseName = disease['name'] ?? 'Maladie inconnue';
              final diseaseProb = (disease['probability'] ?? 0.0) * 100;

              // Extract treatments and symptoms
              List<String> symptoms = [];
              List<String> treatments = [];

              if (disease.containsKey('disease_details') &&
                  disease['disease_details'] != null &&
                  disease['disease_details'] is Map) {
                final details = disease['disease_details'];

                // Get symptoms
                if (details.containsKey('symptoms')) {
                  if (details['symptoms'] is List) {
                    symptoms = List<String>.from(details['symptoms'].map((s) => s.toString()));
                  } else if (details['symptoms'] is String) {
                    symptoms = [details['symptoms']];
                  }
                }

                // Get treatments
                if (details.containsKey('treatment')) {
                  if (details['treatment'] is Map) {
                    final t = details['treatment'] as Map<String, dynamic>;
                    t.forEach((type, list) {
                      if (list is List) {
                        for (var item in list) {
                          if (item is String && item.isNotEmpty) {
                            final prefix = type.isNotEmpty ?
                            type[0].toUpperCase() + type.substring(1) :
                            'Traitement';
                            treatments.add('$prefix: $item');
                          }
                        }
                      }
                    });
                  } else if (details['treatment'] is String) {
                    treatments = ['Traitement: ${details['treatment']}'];
                  }
                }
              }

              diseases.add({
                'name': diseaseName,
                'probability': diseaseProb,
                'symptoms': symptoms,
                'treatments': treatments,
              });
            }
          }

          // If we have diseases, add them to tempSymptoms
          if (diseases.isNotEmpty) {
            for (var disease in diseases) {
              tempSymptoms.add({
                'name': 'Culture: $cropName - ${disease['name']}',
                'probability': disease['probability'],
                'symptoms': disease['symptoms'],
                'treatments': disease['treatments'],
                'useUserImage': true,
                'isCrop': true,
              });
            }
          } else {
            // If no diseases found, at least show the crop
            tempSymptoms.add({
              'name': 'Culture: $cropName',
              'probability': probability,
              'symptoms': ['Aucun symptôme de maladie détecté'],
              'treatments': ['Aucun traitement nécessaire'],
              'useUserImage': true,
              'isCrop': true,
            });
          }
        }
      } else {
        // No suggestions found
        tempSymptoms.add({
          'name': 'Culture: non identifiée',
          'probability': 0,
          'symptoms': ['Aucune culture identifiée dans l\'image'],
          'treatments': ['Essayez avec une autre image'],
          'useUserImage': true,
          'isCrop': true,
        });
      }
    } else {
      // API response didn't contain expected structure
      tempSymptoms.add({
        'name': 'Culture: erreur d\'identification',
        'probability': 0,
        'symptoms': ['Format de réponse API inattendu'],
        'treatments': ['Veuillez réessayer ultérieurement'],
        'useUserImage': true,
        'isCrop': true,
      });
    }

    setState(() {
      _diseaseSymptoms = tempSymptoms;
    });

    // —————————————
    // Persist each result:
    if (tempSymptoms.isNotEmpty) {
      for (var entry in tempSymptoms) {
        try {
          await DatabaseHelper.insertSearch(
            PlantSearch(
              dateTime: DateTime.now().toString(),
              plantName: entry['name'],  // Already has 'Culture:' prefix
              isHealthy: entry['symptoms'][0] == 'Aucun symptôme de maladie détecté',
              imagePath: _image!.path,
              symptoms: (entry['symptoms'] as List).join(', '),
              precautions: '',
              solutions: (entry['treatments'] as List).join(', '),
            ),
          );
        } catch (e) {
          print('Error saving to database: $e');
          // Continue with other entries even if one fails
        }
      }
      _showSnackbar('Cultures et maladies enregistrées dans l\'historique.');
    } else {
      // No crops identified
      try {
        await DatabaseHelper.insertSearch(
          PlantSearch(
            dateTime: DateTime.now().toString(),
            plantName: 'Culture: non identifiée',
            isHealthy: true,
            imagePath: _image!.path,
            symptoms: '',
            precautions: '',
            solutions: '',
          ),
        );
      } catch (e) {
        print('Error saving default entry to database: $e');
      }
      _showSnackbar('Aucune culture identifiée.');
    }
    // —————————————

  } catch (e) {
    print('Error during crop identification: $e');
    _showSnackbar('Erreur lors de l\'identification des cultures: $e');
  } finally {
    setState(() {
      _isLoading = false;
    });
  }
}

 */