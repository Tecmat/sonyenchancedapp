import 'dart:convert';
import 'package:http/http.dart' as http;
import '../models/camera_event.dart';
import '../models/camera_info.dart';
import 'camera_transport.dart';

class FujifilmCameraException implements Exception {
  final String message;
  FujifilmCameraException(this.message);
  @override
  String toString() => 'FujifilmCameraException: $message';
}

class FujifilmCameraApi implements CameraTransport {
  static const String defaultCameraIp = '192.168.1.1';
  static const Duration defaultTimeout = Duration(seconds: 10);

  @override
  final String host;

  FujifilmCameraApi({this.host = defaultCameraIp});

  @override
  CameraProtocol get protocol => CameraProtocol.fujifilmWifi;

  String get baseUrl => 'http://$host';

  Future<Map<String, dynamic>> _get(String path) async {
    try {
      final response = await http.get(Uri.parse('$baseUrl$path')).timeout(defaultTimeout);
      if (response.statusCode != 200) {
        throw FujifilmCameraException('HTTP ${response.statusCode} on $path');
      }
      return jsonDecode(response.body) as Map<String, dynamic>;
    } catch (e) {
      if (e is FujifilmCameraException) rethrow;
      throw FujifilmCameraException('Connection failed: $e');
    }
  }

  Future<Map<String, dynamic>> _post(String path, Map<String, dynamic> body) async {
    try {
      final response = await http
          .post(
            Uri.parse('$baseUrl$path'),
            headers: {'Content-Type': 'application/json'},
            body: jsonEncode(body),
          )
          .timeout(defaultTimeout);
      if (response.statusCode != 200) {
        throw FujifilmCameraException('HTTP ${response.statusCode} on $path');
      }
      return jsonDecode(response.body) as Map<String, dynamic>;
    } catch (e) {
      if (e is FujifilmCameraException) rethrow;
      throw FujifilmCameraException('Connection failed: $e');
    }
  }

  @override
  Future<bool> ping() async {
    try {
      await _get('/camera/api/v1/info');
      return true;
    } catch (_) {
      return false;
    }
  }

  @override
  Future<CameraInfo> getCameraInfo() async {
    final info = await _get('/camera/api/v1/info');
    return CameraInfo.fromJson({
      'modelName': info['model']?.toString() ?? 'Fujifilm',
      'apiVersion': '1.0',
    }, const []);
  }

  @override
  Future<String> startLiveview() async {
    final r = await _get('/camera/api/v1/liveview/stream');
    final url = r['url']?.toString() ?? r['liveviewUrl']?.toString();
    if (url == null) throw FujifilmCameraException('No liveview URL returned');
    return url.startsWith('http') ? url : '$baseUrl$url';
  }

  @override
  Future<void> stopLiveview() async {
    try { await _post('/camera/api/v1/liveview/stop', {}); } catch (_) {}
  }

  @override
  Future<List<String>> takePicture() async {
    await _post('/camera/api/v1/shutter', {'action': 'half-press'});
    await Future.delayed(const Duration(milliseconds: 400));
    final r2 = await _post('/camera/api/v1/shutter', {'action': 'full-press'});
    final url = r2['url']?.toString();
    return url != null ? [url] : [];
  }

  @override
  Future<CameraEvent> getEvent() async {
    final r = await _get('/camera/api/v1/status');
    return CameraEvent.fromJson({'cameraStatus': r['status']?.toString()});
  }

  @override
  Future<void> setShootMode(String mode) async {
    await _post('/camera/api/v1/shootmode', {'mode': mode});
  }

  @override
  Future<String> getShootMode() async {
    final r = await _get('/camera/api/v1/shootmode');
    return r['mode']?.toString() ?? 'P';
  }

  @override
  Future<List<String>> getContentList() async {
    final r = await _get('/camera/api/v1/contents');
    final list = r['contents'] as List<dynamic>? ?? [];
    return list.map((e) => e['url'].toString()).toList();
  }

  @override
  Future<void> setExposureParams({String? iso, String? aperture, String? shutter}) async {
    final body = <String, dynamic>{};
    if (iso != null) body['iso'] = iso;
    if (aperture != null) body['aperture'] = aperture;
    if (shutter != null) body['shutter'] = shutter;
    if (body.isNotEmpty) await _post('/camera/api/v1/exposure', body);
  }
}
