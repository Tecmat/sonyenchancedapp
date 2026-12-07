class CameraInfo {
  final String modelName;
  final String apiVersion;
  final List<String> availableApis;

  const CameraInfo({
    required this.modelName,
    required this.apiVersion,
    required this.availableApis,
  });

  factory CameraInfo.fromJson(Map<String, dynamic> json, List<String> apis) {
    return CameraInfo(
      modelName: json['modelName'] as String? ?? 'Unknown',
      apiVersion: json['apiVersion'] as String? ?? '1.0',
      availableApis: apis,
    );
  }
}
