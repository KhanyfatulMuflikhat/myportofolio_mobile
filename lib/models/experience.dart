import 'package:json_annotation/json_annotation.dart';

part 'experience.g.dart';

/// Experience entry synchronized with the DRF `ExperienceSerializer`.
///
/// Dates stay as `yyyy-MM-dd` strings, the exact format DRF reads and writes.
/// Fields computed by the server are excluded from request bodies.
@JsonSerializable(fieldRename: FieldRename.snake)
class Experience {
  const Experience({
    required this.title,
    required this.description,
    required this.category,
    required this.startedAt,
    this.endedAt,
    this.thumbnail,
    this.id,
    this.categoryDisplay = '',
    this.isOngoing = true,
    this.starCount = 0,
    this.isStarred = false,
    this.starredByNames = '',
  });

  factory Experience.fromJson(Map<String, dynamic> json) =>
      _$ExperienceFromJson(json);

  /// Assigned by the server.
  @JsonKey(includeToJson: false)
  final String? id;
  final String title;
  final String description;
  final String category;
  final String startedAt;

  /// Null means the experience is still ongoing.
  final String? endedAt;
  final String? thumbnail;

  @JsonKey(includeToJson: false, defaultValue: '')
  final String categoryDisplay;
  @JsonKey(includeToJson: false, defaultValue: true)
  final bool isOngoing;
  @JsonKey(includeToJson: false, defaultValue: 0)
  final int starCount;
  @JsonKey(includeToJson: false, defaultValue: false)
  final bool isStarred;
  @JsonKey(includeToJson: false, defaultValue: '')
  final String starredByNames;

  Map<String, dynamic> toJson() => _$ExperienceToJson(this);
}
