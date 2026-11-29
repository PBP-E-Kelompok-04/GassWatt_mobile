import 'package:json_annotation/json_annotation.dart';

part 'saved_location.g.dart';

@JsonSerializable(fieldRename: FieldRename.snake)
class SavedLocation {
  const SavedLocation({
      this.id,
      required this.name,
      required this.latitude,
      required this.longitude,
      this.isActive = false,
      this.createdAt,
  });

  @JsonKey(includeToJson: false)
  final int? id;

  final String name;
  final double latitude;
  final double longitude;

  @JsonKey(includeToJson: false)
  final bool isActive;

  @JsonKey(includeToJson: false)
  final DateTime? createdAt;

  factory SavedLocation.fromJson(Map<String, dynamic> json) => _$SavedLocationFromJson(json);

  Map<String, dynamic> toJson() => _$SavedLocationToJson(this);
}