/// Structured plant-pathology advisory entry for a sugarcane leaf class.
class DiseaseAdvisory {
  final String className;
  final String displayName;
  final String pathogen;
  final String pathogenType;
  final String severityLevel;
  final String summary;
  final List<String> keywords;
  final String confirmationCheck;
  final List<String> immediateActions;
  final List<String> bioAgents;
  final List<String> chemicalControl;
  final String antibioticsNote;
  final List<String> prevention;

  const DiseaseAdvisory({
    required this.className,
    required this.displayName,
    required this.pathogen,
    required this.pathogenType,
    required this.severityLevel,
    required this.summary,
    required this.keywords,
    required this.confirmationCheck,
    required this.immediateActions,
    required this.bioAgents,
    required this.chemicalControl,
    required this.antibioticsNote,
    required this.prevention,
  });

  bool get isHealthy => className.toLowerCase() == 'healthy';
  bool get isFungal => pathogenType.toLowerCase() == 'fungus';
  bool get isViral => pathogenType.toLowerCase() == 'virus';

  factory DiseaseAdvisory.fromJson(
    String className,
    Map<String, dynamic> json,
  ) {
    return DiseaseAdvisory(
      className: className,
      displayName: (json['display_name'] as String?) ?? className,
      pathogen: (json['pathogen'] as String?) ?? 'Unknown',
      pathogenType: (json['pathogen_type'] as String?) ?? 'None',
      severityLevel: (json['severity_level'] as String?) ?? 'Unknown',
      summary: (json['summary'] as String?) ?? '',
      keywords: _toStringList(json['keywords']),
      confirmationCheck: (json['confirmation_check'] as String?) ?? '',
      immediateActions: _toStringList(json['immediate_actions']),
      bioAgents: _toStringList(json['bio_agents']),
      chemicalControl: _toStringList(json['chemical_control']),
      antibioticsNote: (json['antibiotics_note'] as String?) ?? '',
      prevention: _toStringList(json['prevention']),
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'class_name': className,
      'display_name': displayName,
      'pathogen': pathogen,
      'pathogen_type': pathogenType,
      'severity_level': severityLevel,
      'summary': summary,
      'keywords': keywords,
      'confirmation_check': confirmationCheck,
      'immediate_actions': immediateActions,
      'bio_agents': bioAgents,
      'chemical_control': chemicalControl,
      'antibiotics_note': antibioticsNote,
      'prevention': prevention,
    };
  }

  static List<String> _toStringList(dynamic value) {
    if (value is List) {
      return value.map((e) => e.toString()).toList();
    }
    return const [];
  }
}
