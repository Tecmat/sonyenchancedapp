class CameraEvent {
  final String? liveviewStatus;
  final String? shootMode;
  final String? cameraStatus;
  final List<String>? postviewImageUrls;
  final int? batteryLevel;

  const CameraEvent({
    this.liveviewStatus,
    this.shootMode,
    this.cameraStatus,
    this.postviewImageUrls,
    this.batteryLevel,
  });

  factory CameraEvent.fromJson(Map<String, dynamic> json) {
    return CameraEvent(
      liveviewStatus: _extract(json, 'liveviewStatus'),
      shootMode: _extract(json, 'shootMode'),
      cameraStatus: _extract(json, 'cameraStatus'),
      batteryLevel: _extractInt(json, 'batteryLevel'),
      postviewImageUrls: _extractPostview(json),
    );
  }

  static String? _extract(Map<String, dynamic> json, String key) {
    for (final entry in json.entries) {
      if (entry.value is Map<String, dynamic>) {
        final inner = entry.value as Map<String, dynamic>;
        final type = inner['type'] as String?;
        if (type == key) {
          return inner['current']?.toString();
        }
      }
    }
    return null;
  }

  static int? _extractInt(Map<String, dynamic> json, String key) {
    for (final entry in json.entries) {
      if (entry.value is Map<String, dynamic>) {
        final inner = entry.value as Map<String, dynamic>;
        if (inner['type'] == key) {
          return inner['current'] as int?;
        }
      }
    }
    return null;
  }

  static List<String>? _extractPostview(Map<String, dynamic> json) {
    for (final entry in json.entries) {
      if (entry.value is Map<String, dynamic>) {
        final inner = entry.value as Map<String, dynamic>;
        if (inner['type'] == 'postviewImageUrl') {
          final url = inner['postviewImageUrl'] as String?;
          if (url != null) return [url];
        }
      }
    }
    return null;
  }
}
