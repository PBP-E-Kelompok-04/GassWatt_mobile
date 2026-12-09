import 'package:json_annotation/json_annotation.dart';

part 'electricity.g.dart';

@JsonSerializable(fieldRename: FieldRename.snake)
class ElectricitySurvey {
  const ElectricitySurvey({
    this.id,
    this.user,
    required this.deviceType,
    this.deviceTypeDisplay,
    this.deviceName,
    required this.quantity,
    required this.powerWatts,
    required this.dailyUsageHours,
    this.notes,
    this.dailyEmissionCo2 = 0,
    this.dailyConsumptionKwh = 0,
    this.createdAt,
  });

  factory ElectricitySurvey.fromJson(Map<String, dynamic> json) =>
      _$ElectricitySurveyFromJson(json);

  static const deviceChoices = {
    'lamp': 'Lampu',
    'fan': 'Kipas Angin',
    'ac': 'AC',
    'refrigerator': 'Kulkas',
    'television': 'Televisi',
    'laptop': 'Laptop',
    'desktop': 'Komputer Desktop',
    'washing_machine': 'Mesin Cuci',
    'other': 'Perangkat Lainnya',
  };

  static const standardPower = {
    'lamp': 10,
    'fan': 50,
    'ac': 1000,
    'refrigerator': 150,
    'television': 100,
    'laptop': 65,
    'desktop': 300,
    'washing_machine': 500,
  };

  @JsonKey(includeToJson: false)
  final String? id;

  @JsonKey(includeToJson: false)
  final int? user;

  final String deviceType;

  @JsonKey(includeToJson: false)
  final String? deviceTypeDisplay;
  final String? deviceName;
  final int quantity;

  @JsonKey(fromJson: _numberFromJson, toJson: _numberToJson)
  final double powerWatts;

  final int dailyUsageHours;
  final String? notes;

  @JsonKey(
    includeToJson: false,
    fromJson: _numberFromJson,
    toJson: _numberToJson,
  )
  final double dailyEmissionCo2;

  @JsonKey(
    includeToJson: false,
    fromJson: _numberFromJson,
    toJson: _numberToJson,
  )
  final double dailyConsumptionKwh;

  @JsonKey(includeToJson: false)
  final DateTime? createdAt;

  String get label =>
      deviceType == 'other' && (deviceName?.trim().isNotEmpty ?? false)
      ? deviceName!
      : deviceTypeDisplay ?? deviceChoices[deviceType] ?? deviceType;

  Map<String, dynamic> toJson() => _$ElectricitySurveyToJson(this);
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
