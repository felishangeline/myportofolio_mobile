import 'package:json_annotation/json_annotation.dart';
import 'package:myportofolio_mobile/models/json_helpers.dart';

part 'experience.g.dart';

@JsonSerializable(fieldRename: FieldRename.snake)
class Experience {
  const Experience({
    this.id,
    required this.title,
    required this.description,
    required this.category,
    this.thumbnail,
    this.startedAt,
    this.endedAt,
    this.isOngoing = true,
    this.starCount = 0,
  });

  @JsonKey(includeToJson: false, fromJson: idFromJson)
  final String? id;
  final String title;
  final String description;
  final String category;
  final String? thumbnail;
  @JsonKey(includeToJson: false)
  final DateTime? startedAt;
  final DateTime? endedAt;
  @JsonKey(includeToJson: false)
  final bool isOngoing;
  @JsonKey(includeToJson: false)
  final int starCount;

  factory Experience.fromJson(Map<String, dynamic> json) =>
      _$ExperienceFromJson(json);

  Map<String, dynamic> toJson() => _$ExperienceToJson(this);
}
