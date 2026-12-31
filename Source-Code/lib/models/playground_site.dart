class PlaygroundSite {
  const PlaygroundSite({
    required this.id,
    required this.name,
    required this.location,
    required this.ageGroup,
    required this.surfaceType,
    this.notes = '',
    required this.createdAt,
  });

  final String id;
  final String name;
  final String location;
  final String ageGroup;
  final String surfaceType;
  final String notes;
  final DateTime createdAt;

  PlaygroundSite copyWith({
    String? name,
    String? location,
    String? ageGroup,
    String? surfaceType,
    String? notes,
  }) {
    return PlaygroundSite(
      id: id,
      name: name ?? this.name,
      location: location ?? this.location,
      ageGroup: ageGroup ?? this.ageGroup,
      surfaceType: surfaceType ?? this.surfaceType,
      notes: notes ?? this.notes,
      createdAt: createdAt,
    );
  }

  Map<String, dynamic> toJson() => {
    'id': id,
    'name': name,
    'location': location,
    'ageGroup': ageGroup,
    'surfaceType': surfaceType,
    'notes': notes,
    'createdAt': createdAt.toIso8601String(),
  };

  factory PlaygroundSite.fromJson(Map<String, dynamic> json) {
    return PlaygroundSite(
      id: json['id'] as String? ?? '',
      name: json['name'] as String? ?? 'Unnamed Playground',
      location: json['location'] as String? ?? '',
      ageGroup: json['ageGroup'] as String? ?? 'All ages',
      surfaceType: json['surfaceType'] as String? ?? 'Engineered Wood Fiber',
      notes: json['notes'] as String? ?? '',
      createdAt:
          DateTime.tryParse(json['createdAt'] as String? ?? '') ??
          DateTime.now(),
    );
  }
}
