import 'dart:io';
import 'package:flutter/material.dart';
import '../models/plant_suggestion.dart';
import '../utils/formatting_utils.dart';
import '../FullscreenImagePage.dart';

/// Shows plant details in a modal bottom sheet
void showPlantDetailsDialog(BuildContext context, PlantSuggestion plant) {
  showModalBottomSheet(
    context: context,
    isScrollControlled: true,
    backgroundColor: Colors.transparent,
    builder: (context) => DraggableScrollableSheet(
      initialChildSize: 0.8,
      maxChildSize: 0.95,
      minChildSize: 0.5,
      builder: (_, controller) => Container(
        decoration: BoxDecoration(
          color: Theme.of(context).scaffoldBackgroundColor,
          borderRadius: BorderRadius.vertical(top: Radius.circular(20)),
        ),
        child: Column(
          children: [
            Container(
              padding: EdgeInsets.all(16),
              decoration: BoxDecoration(
                color: Colors.green.withOpacity(0.1),
                borderRadius: BorderRadius.vertical(top: Radius.circular(20)),
              ),
              child: Column(
                children: [
                  // Drag handle
                  Center(
                    child: Container(
                      width: 40,
                      height: 5,
                      decoration: BoxDecoration(
                        color: Colors.grey[300],
                        borderRadius: BorderRadius.circular(10),
                      ),
                      margin: EdgeInsets.only(bottom: 16),
                    ),
                  ),
                  // Title and probability
                  Text(
                    plant.name,
                    style: TextStyle(
                      fontSize: 24,
                      fontWeight: FontWeight.bold,
                      fontStyle: FontStyle.italic,
                    ),
                    textAlign: TextAlign.center,
                  ),
                  if (plant.commonNames.isNotEmpty)
                    Padding(
                      padding: EdgeInsets.only(top: 8),
                      child: Text(
                        plant.commonNames.join(', '),
                        style: TextStyle(
                          fontSize: 16,
                          color: Colors.grey[600],
                        ),
                        textAlign: TextAlign.center,
                      ),
                    ),
                  Container(
                    margin: EdgeInsets.symmetric(vertical: 8),
                    padding: EdgeInsets.symmetric(horizontal: 12, vertical: 6),
                    decoration: BoxDecoration(
                      color: Colors.green.withOpacity(0.2),
                      borderRadius: BorderRadius.circular(20),
                    ),
                    child: Text(
                      'Probabilité: ${plant.probability.toStringAsFixed(1)}%',
                      style: TextStyle(
                        color: Colors.green[700],
                        fontWeight: FontWeight.bold,
                      ),
                    ),
                  ),
                ],
              ),
            ),
            Expanded(
              child: SingleChildScrollView(
                controller: controller,
                padding: EdgeInsets.all(16),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    // Image Gallery with page indicator
                    if (plant.plantImages.isNotEmpty)
                      _buildImageGallery(context, plant),

                    SizedBox(height: 24),

                    // Description Section
                    if (plant.description.isNotEmpty)
                      _buildInfoSection(
                        'Description',
                        plant.description,
                        icon: Icons.info_outline,
                      ),

                    // Taxonomy Section with custom formatting
                    if (plant.taxonomy.isNotEmpty)
                      _buildExpandableInfoSection(
                        'Classification Taxonomique',
                        FormattingUtils.formatTaxonomy(plant.taxonomy),
                        icon: Icons.account_tree,
                      ),

                    // Growing Information
                    if (plant.growth.isNotEmpty)
                      _buildExpandableInfoSection(
                        'Informations de Croissance',
                        FormattingUtils.formatGrowthInfo(plant.growth),
                        icon: Icons.eco,
                      ),

                    // Care Instructions
                    if (plant.watering.isNotEmpty ||
                        plant.cultivation.isNotEmpty)
                      _buildExpandableInfoSection(
                        'Soins et Entretien',
                        _buildCareInstructions(plant),
                        icon: Icons.water_drop,
                      ),

                    // Edible Parts
                    if (plant.edibleParts.isNotEmpty)
                      _buildInfoSection(
                        'Parties Comestibles',
                        plant.edibleParts.join('\n• '),
                        icon: Icons.restaurant_menu,
                        prefix: '• ',
                      ),

                    // Warnings and Precautions
                    if (plant.toxicity.isNotEmpty)
                      _buildInfoSection(
                        'Avertissements',
                        plant.toxicity,
                        icon: Icons.warning_amber,
                        isWarning: true,
                      ),

                    // Additional Information
                    if (plant.hardiness.isNotEmpty)
                      _buildInfoSection(
                        'Zone de Rusticité',
                        plant.hardiness,
                        icon: Icons.thermostat,
                      ),

                    SizedBox(height: 40),
                  ],
                ),
              ),
            ),
          ],
        ),
      ),
    ),
  );
}

/// Build image gallery with page view
Widget _buildImageGallery(BuildContext context, PlantSuggestion plant) {
  return Container(
    height: 250,
    child: Stack(
      children: [
        PageView.builder(
          itemCount: plant.plantImages.length,
          itemBuilder: (context, index) {
            return Padding(
              padding: EdgeInsets.symmetric(horizontal: 4),
              child: GestureDetector(
                onTap: () {
                  Navigator.push(
                    context,
                    MaterialPageRoute(
                      builder: (_) => FullscreenImagePage(
                        networkUrl: plant.plantImages[index],
                      ),
                    ),
                  );
                },
                child: Hero(
                  tag: 'plantImage$index',
                  child: ClipRRect(
                    borderRadius: BorderRadius.circular(12),
                    child: Image.network(
                      plant.plantImages[index],
                      fit: BoxFit.cover,
                      errorBuilder: (context, error, stackTrace) =>
                          Container(
                        color: Colors.grey[200],
                        child: Center(
                          child: Icon(Icons.image_not_supported, size: 50),
                        ),
                      ),
                    ),
                  ),
                ),
              ),
            );
          },
        ),
      ],
    ),
  );
}

/// Build care instructions string
String _buildCareInstructions(PlantSuggestion plant) {
  List<String> instructions = [];

  // Add Wikipedia care instructions if available
  if (plant.wikiCareInstructions.isNotEmpty) {
    instructions.add('📚 Informations générales:\n${plant.wikiCareInstructions}');
  }

  // Add watering instructions if available
  if (plant.watering.isNotEmpty) {
    instructions.add('\n💧 Arrosage:\n${plant.watering}');
  }

  // Add detailed cultivation instructions if available
  if (plant.cultivationDetails.isNotEmpty) {
    final cultivation = plant.cultivationDetails;

    if (cultivation.containsKey('soil') && cultivation['soil'] != null) {
      instructions.add('\n🌱 Sol:\n${cultivation['soil']}');
    }

    if (cultivation.containsKey('light') && cultivation['light'] != null) {
      instructions.add('\n☀️ Lumière:\n${cultivation['light']}');
    }

    if (cultivation.containsKey('propagation') &&
        cultivation['propagation'] != null) {
      instructions.add('\n🌿 Propagation:\n${cultivation['propagation']}');
    }

    if (cultivation.containsKey('pruning') && cultivation['pruning'] != null) {
      instructions.add('\n✂️ Taille:\n${cultivation['pruning']}');
    }

    if (cultivation.containsKey('pests') && cultivation['pests'] != null) {
      instructions.add('\n🐛 Parasites communs:\n${cultivation['pests']}');
    }

    if (cultivation.containsKey('diseases') &&
        cultivation['diseases'] != null) {
      instructions.add('\n🦠 Maladies communes:\n${cultivation['diseases']}');
    }

    if (cultivation.containsKey('temperature') &&
        cultivation['temperature'] != null) {
      instructions.add('\n🌡️ Température:\n${cultivation['temperature']}');
    }

    if (cultivation.containsKey('humidity') && cultivation['humidity'] != null) {
      instructions.add('\n💨 Humidité:\n${cultivation['humidity']}');
    }

    if (cultivation.containsKey('fertilizer') &&
        cultivation['fertilizer'] != null) {
      instructions.add('\n🌺 Fertilisation:\n${cultivation['fertilizer']}');
    }
  }

  // If no care instructions are available, provide a default message
  if (instructions.isEmpty) {
    instructions.add(
        'Aucune information détaillée sur les soins n\'est disponible pour cette plante. ' +
            'Nous vous recommandons de consulter un expert en jardinage local ou une pépinière pour des conseils spécifiques.');
  }

  return instructions.join('\n\n');
}

/// Build expandable info section with icon
Widget _buildExpandableInfoSection(
  String title,
  String content, {
  IconData? icon,
}) {
  return Card(
    margin: EdgeInsets.symmetric(vertical: 8),
    shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
    child: ExpansionTile(
      leading: icon != null ? Icon(icon, color: Colors.green) : null,
      title: Text(
        title,
        style: TextStyle(
          fontWeight: FontWeight.bold,
          fontSize: 16,
        ),
      ),
      children: [
        Padding(
          padding: EdgeInsets.all(16),
          child: Text(content),
        ),
      ],
    ),
  );
}

/// Build info section widget
Widget _buildInfoSection(
  String title,
  String content, {
  IconData? icon,
  bool isWarning = false,
  String prefix = '',
}) {
  return Card(
    margin: EdgeInsets.symmetric(vertical: 8),
    shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
    child: Padding(
      padding: EdgeInsets.all(16),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              if (icon != null)
                Icon(
                  icon,
                  color: isWarning ? Colors.red : Colors.green,
                  size: 24,
                ),
              if (icon != null) SizedBox(width: 8),
              Text(
                title,
                style: TextStyle(
                  fontWeight: FontWeight.bold,
                  fontSize: 16,
                  color: isWarning ? Colors.red : null,
                ),
              ),
            ],
          ),
          SizedBox(height: 8),
          Text(
            prefix + content,
            style: TextStyle(
              color: isWarning ? Colors.red[700] : null,
            ),
          ),
        ],
      ),
    ),
  );
}
