class Weather {
  final String city;
  final String country;
  final double temperature;
  final String condition;
  final String icon;
  String notes;

  Weather({
    required this.city,
    required this.country,
    required this.temperature,
    required this.condition,
    required this.icon,
    this.notes = '',
  });

  factory Weather.fromJson(Map<String, dynamic> json) {
    return Weather(
      city: json['location']['name'],
      country: json['location']['country'],
      temperature: json['current']['temp_c'].toDouble(),
      condition: json['current']['condition']['text'],
      icon: "https:${json['current']['condition']['icon']}",
      notes: json['notes'] ?? '',
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'city': city,
      'country': country,
      'temperature': temperature,
      'condition': condition,
      'icon': icon,
      'notes': notes,
    };
  }

  factory Weather.fromMap(Map<String, dynamic> map) {
    return Weather(
      city: map['city'],
      country: map['country'],
      temperature: map['temperature'].toDouble(),
      condition: map['condition'],
      icon: map['icon'],
      notes: map['notes'] ?? '',
    );
  }

  Weather copyWith({String? notes}) {
    return Weather(
      city: city,
      country: country,
      temperature: temperature,
      condition: condition,
      icon: icon,
      notes: notes ?? this.notes,
    );
  }
}
