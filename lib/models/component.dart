class ComponentModel {
  final String id;
  final String name;
  final String description;
  final String voltage;
  final List<String> applications;
  final String? tutorial;
  final String? referenceImage;
  final String? circuitExample;
  final String? pinDiagram;
  final List<String> keywords;

  ComponentModel({
    required this.id,
    required this.name,
    required this.description,
    required this.voltage,
    required this.applications,
    this.tutorial,
    this.referenceImage,
    this.circuitExample,
    this.pinDiagram,
    required this.keywords,
  });

  factory ComponentModel.fromJson(Map<String, dynamic> json) {
    return ComponentModel(
      id: json['id'] ?? '',
      name: json['name'] ?? '',
      description: json['description'] ?? '',
      voltage: json['voltage'] ?? 'N/A',
      applications: List<String>.from(json['applications'] ?? []),
      tutorial: json['tutorial'],
      referenceImage: json['referenceImage'],
      keywords: List<String>.from(json['keywords'] ?? []),
    );
  }
}
