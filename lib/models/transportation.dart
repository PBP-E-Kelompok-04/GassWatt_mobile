import 'package:json_annotation/json_annotation.dart';

part 'transportation.g.dart';

@JsonSerializable(fieldRename: FieldRename.snake)
class TransportationSurvey {
  const TransportationSurvey({
    this.id,
    this.user,
    required this.transportMode,
    required this.dailyDistanceKm,
    this.notes,
    this.dailyEmissionCo2 = 0,
    this.createdAt,
  });

  factory TransportationSurvey.fromJson(Map<String, dynamic> json) =>
      _$TransportationSurveyFromJson(json);

  static const transportChoices = {
    'walk_bike': 'Jalan Kaki / Sepeda',
    'krl_mrt_lrt': 'KRL / MRT / LRT',
    'busway': 'Busway / TransJakarta',
    'motor_ice': 'Motor Bensin (ICE)',
    'car_ice': 'Mobil Bensin (ICE)',
    'motor_ev': 'Motor Listrik (EV)',
    'car_ev': 'Mobil Listrik (EV)',
  };

  static const emissionFactors = {
    'walk_bike': 0.000,
    'krl_mrt_lrt': 0.035,
    'busway': 0.089,
    'motor_ice': 0.090,
    'car_ice': 0.190,
    'motor_ev': 0.030,
    'car_ev': 0.070,
  };

  @JsonKey(includeToJson: false)
  final String? id;

  @JsonKey(includeIfNull: false)
  final int? user;

  final String transportMode;

  @JsonKey(fromJson: _numberFromJson, toJson: _numberToJson)
  final double dailyDistanceKm;

  @JsonKey(includeIfNull: false)
  final String? notes;

  @JsonKey(includeToJson: false, defaultValue: 0, fromJson: _numberFromJson)
  final double dailyEmissionCo2;

  @JsonKey(includeToJson: false)
  final DateTime? createdAt;

  Map<String, dynamic> toJson() => _$TransportationSurveyToJson(this);
}

double _numberFromJson(Object? value) {
  if (value is num) {
    return value.toDouble();
  }
  if (value is String) {
    return double.parse(value);
  }
  throw FormatException('Expected a number or numeric string, got $value');
}

double _numberToJson(double value) => value;
