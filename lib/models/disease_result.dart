class DiseaseResult {
  final String name;
  final double probability;
  final List<String> symptoms;
  final List<String> treatments;
  final List<String> precautions;

  DiseaseResult({
    required this.name,
    required this.probability,
    required this.symptoms,
    required this.treatments,
    required this.precautions,
  });

}
