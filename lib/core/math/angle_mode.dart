/// Unit convention used for trigonometric functions.
enum AngleMode { degrees, radians, gradians }

extension AngleModeLabel on AngleMode {
  String get label => switch (this) {
        AngleMode.degrees => 'DEG',
        AngleMode.radians => 'RAD',
        AngleMode.gradians => 'GRAD',
      };
}
