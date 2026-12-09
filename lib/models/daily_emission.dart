import 'package:json_annotation/json_annotation.dart';

part 'daily_emission.g.dart';

@JsonSerializable(fieldRename: FieldRename.snake)
class DailyEmissionLog {
  const DailyEmissionLog({
    this.id,
    required this.user,
    required this.date,
    required this.totalEmissionCo2,
  });

  factory DailyEmissionLog.fromJson(Map<String, dynamic> json) =>
      _$DailyEmissionLogFromJson(json);

  @JsonKey(includeToJson: false)
  final String? id;

  @JsonKey(includeIfNull: false)
  final int? user;

  final DateTime date;

  @JsonKey(fromJson: _numberFromJson)
  final double totalEmissionCo2;

  Map<String, dynamic> toJson() => _$DailyEmissionLogToJson(this);
}

double _numberFromJson(Object? value) {
  if (value is num) return value.toDouble();
  if (value is String) return double.parse(value);
  throw FormatException('Expected a number or numeric string, got $value');
}
