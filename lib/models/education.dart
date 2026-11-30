import 'package:json_annotation/json_annotation.dart';

part 'education.g.dart';

@JsonSerializable(fieldRename: FieldRename.snake)
class Education {
  const Education({
    this.id,
    required this.institution,
    required this.program,
    required this.startYear,
    this.endYear,
  });

  @JsonKey(includeToJson: false)
  final String? id;
  final String institution;
  final String program;
  final int startYear;
  final int? endYear;

  factory Education.fromJson(Map<String, dynamic> json) =>
      _$EducationFromJson(json);

  Map<String, dynamic> toJson() => _$EducationToJson(this);
}
