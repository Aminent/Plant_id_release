import 'package:flutter/material.dart';
import 'dart:io';
import '../models/disease_result.dart';

/// Widget to display disease identification results
class DiseaseResultsSection extends StatelessWidget {
  final List<DiseaseResult> diseases;
  final File? image;

  const DiseaseResultsSection({
    required this.diseases,
    this.image,
  });

  @override
  Widget build(BuildContext context) {
    if (diseases.isEmpty) {
      return Text('Aucun résultat disponible.');
    }

    return ListView.builder(
      shrinkWrap: true,
      physics: NeverScrollableScrollPhysics(),
      itemCount: diseases.length,
      itemBuilder: (context, index) {
        final disease = diseases[index];
        return Card(
          elevation: 3,
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(15),
          ),
          margin: EdgeInsets.symmetric(vertical: 10),
          child: ExpansionTile(
            leading: ClipRRect(
              borderRadius: BorderRadius.circular(10),
              child: image != null
                  ? Image.file(
                      image!,
                      width: 60,
                      height: 60,
                      fit: BoxFit.cover,
                    )
                  : Icon(
                      Icons.medical_services,
                      size: 40,
                      color: Colors.purple,
                    ),
            ),
            title: Text(disease.name),
            subtitle: Text(
                'Probabilité : ${disease.probability.toStringAsFixed(2)} %'),
            children: [
              Padding(
                padding: const EdgeInsets.all(16.0),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    // Symptoms section
                    if (disease.symptoms.isNotEmpty)
                      Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            'Symptômes :',
                            style: TextStyle(
                              fontWeight: FontWeight.bold,
                              fontSize: 16,
                            ),
                          ),
                          SizedBox(height: 8),
                          Container(
                            padding: EdgeInsets.all(12),
                            decoration: BoxDecoration(
                              color: Colors.grey.shade100,
                              borderRadius: BorderRadius.circular(8),
                            ),
                            child: Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: disease.symptoms
                                  .map<Widget>((symptom) {
                                return Padding(
                                  padding: const EdgeInsets.symmetric(
                                      vertical: 4.0),
                                  child: Row(
                                    crossAxisAlignment:
                                        CrossAxisAlignment.start,
                                    children: [
                                      Icon(Icons.fiber_manual_record,
                                          size: 12, color: Colors.purple),
                                      SizedBox(width: 8),
                                      Expanded(
                                        child: Text(symptom),
                                      ),
                                    ],
                                  ),
                                );
                              }).toList(),
                            ),
                          ),
                          SizedBox(height: 16),
                        ],
                      ),

                    // Treatment section with subsections
                    if (disease.treatments.isNotEmpty)
                      Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            'Traitements recommandés :',
                            style: TextStyle(
                              fontWeight: FontWeight.bold,
                              fontSize: 16,
                            ),
                          ),
                          SizedBox(height: 8),
                          ..._buildGroupedTreatments(disease.treatments),
                        ],
                      ),
                  ],
                ),
              ),
            ],
          ),
        );
      },
    );
  }

  /// Build grouped treatments by type (Biological, Chemical, Prevention)
  List<Widget> _buildGroupedTreatments(List<String> treatments) {
    // Group treatments by type
    Map<String, List<String>> groupedTreatments = {
      'Biologique': [],
      'Chimique': [],
      'Prévention': [],
      'Autre': []
    };

    // Parse treatments and group them
    for (var treatment in treatments) {
      if (treatment.toLowerCase().startsWith('biologique:') ||
          treatment.toLowerCase().startsWith('biological:')) {
        groupedTreatments['Biologique']!.add(
            treatment.substring(treatment.indexOf(':') + 1).trim());
      } else if (treatment.toLowerCase().startsWith('chimique:') ||
          treatment.toLowerCase().startsWith('chemical:')) {
        groupedTreatments['Chimique']!.add(
            treatment.substring(treatment.indexOf(':') + 1).trim());
      } else if (treatment.toLowerCase().startsWith('prévention:') ||
          treatment.toLowerCase().startsWith('prevention:')) {
        groupedTreatments['Prévention']!.add(
            treatment.substring(treatment.indexOf(':') + 1).trim());
      } else {
        groupedTreatments['Autre']!.add(treatment);
      }
    }

    // Build widgets for each group that has items
    List<Widget> treatmentWidgets = [];

    groupedTreatments.forEach((type, items) {
      if (items.isNotEmpty) {
        treatmentWidgets.add(
          Padding(
            padding: const EdgeInsets.only(top: 8.0, bottom: 4.0),
            child: Text(
              type,
              style: TextStyle(
                fontWeight: FontWeight.w600,
                fontSize: 15,
              ),
            ),
          ),
        );

        // Add individual treatment items
        for (var item in items) {
          treatmentWidgets.add(
            Padding(
              padding: const EdgeInsets.only(left: 8.0, bottom: 8.0),
              child: Row(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Icon(_getIconForTreatmentType(type),
                      size: 18, color: _getColorForTreatmentType(type)),
                  SizedBox(width: 8),
                  Expanded(
                    child: Text(item),
                  ),
                ],
              ),
            ),
          );
        }

        treatmentWidgets.add(SizedBox(height: 4));
      }
    });

    return treatmentWidgets;
  }

  /// Get the appropriate icon for each treatment type
  IconData _getIconForTreatmentType(String type) {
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

  /// Get the appropriate color for each treatment type
  Color _getColorForTreatmentType(String type) {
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
