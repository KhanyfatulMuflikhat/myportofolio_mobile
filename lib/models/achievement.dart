import 'package:json_annotation/json_annotation.dart';

part 'achievement.g.dart';

/// Achievement entry synchronized with the DRF `AchievementSerializer`.
@JsonSerializable(fieldRename: FieldRename.snake)
class Achievement {
  const Achievement({
    required this.title,
    required this.issuer,
    required this.description,
    required this.level,
    required this.dateAchieved,
    this.certificateUrl,
    this.id,
    this.levelDisplay = '',
    this.starCount = 0,
    this.isStarred = false,
    this.starredByNames = '',
  });

  factory Achievement.fromJson(Map<String, dynamic> json) =>
      _$AchievementFromJson(json);

  /// Assigned by the server.
  @JsonKey(includeToJson: false)
  final String? id;
  final String title;
  final String issuer;
  final String description;
  final String level;

  /// `yyyy-MM-dd`.
  final String dateAchieved;
  final String? certificateUrl;

  @JsonKey(includeToJson: false, defaultValue: '')
  final String levelDisplay;
  @JsonKey(includeToJson: false, defaultValue: 0)
  final int starCount;
  @JsonKey(includeToJson: false, defaultValue: false)
  final bool isStarred;
  @JsonKey(includeToJson: false, defaultValue: '')
  final String starredByNames;

  Map<String, dynamic> toJson() => _$AchievementToJson(this);
}
