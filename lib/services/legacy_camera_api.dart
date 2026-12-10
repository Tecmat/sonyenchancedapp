import 'dart:convert';
import 'package:http/http.dart' as http;
import '../models/camera_event.dart';
import '../models/camera_info.dart';
import 'camera_transport.dart';

class SonyCameraException implements Exception {
  final String message;
  final int? errorCode;
  SonyCameraException(this.message, {this.errorCode});

  @override
  String toString() => 'SonyCameraException: $message (code: $errorCode)';
}

class LegacyCameraApi implements CameraTransport {
  static const String defaultCameraIp = '192.168.122.1';
  static const String cameraEndpoint = '/sony/camera';
  static const String avContentEndpoint = '/sony/avContent';
  static const Duration defaultTimeout = Duration(seconds: 10);

  @override
  final String host;
  int _id = 0;

  LegacyCameraApi({this.host = defaultCameraIp});

  @override
  CameraProtocol get protocol => CameraProtocol.legacyWifi;

  String get baseUrl => 'http://$host:8080';

  Future<Map<String, dynamic>> call(
    String method, [
    List<dynamic> params = const [],
    String version = '1.0',
    String endpoint = cameraEndpoint,
  ]) async {
    final id = ++_id;
    final body = jsonEncode({
      'method': method,
      'params': params,
      'id': id,
      'version': version,
    });

    try {
      final response = await http
          .post(
            Uri.parse('$baseUrl$endpoint'),
            headers: {'Content-Type': 'application/json'},
            body: body,
          )
          .timeout(defaultTimeout);

      final decoded = jsonDecode(response.body) as Map<String, dynamic>;

      if (decoded.containsKey('error')) {
        final err = decoded['error'] as List<dynamic>;
        throw SonyCameraException(err[1].toString(), errorCode: err[0] as int?);
      }

      return decoded;
    } on SonyCameraException {
      rethrow;
    } catch (e) {
      throw SonyCameraException('Connection failed: $e');
    }
  }

  Future<List<String>> getAvailableApiList() async {
    final result = await call('getAvailableApiList');
    final list = result['result'] as List<dynamic>;
    if (list.isEmpty) return [];
    return (list[0] as List<dynamic>).map((e) => e.toString()).toList();
  }

  @override
  Future<CameraInfo> getCameraInfo() async {
    final apis = await getAvailableApiList();
    final appInfoResult = await call('getApplicationInfo');
    final appInfo = appInfoResult['result'] as List<dynamic>;
    return CameraInfo.fromJson({
      'modelName': appInfo.isNotEmpty ? appInfo[0].toString() : 'Unknown',
      'apiVersion': '1.0',
    }, apis);
  }

  @override
  Future<bool> ping() async {
    try {
      await call('getVersions');
      return true;
    } catch (_) {
      return false;
    }
  }

  @override
  Future<String> startLiveview() async {
    final result = await call('startLiveview');
    final urls = result['result'] as List<dynamic>;
    return urls[0].toString();
  }

  @override
  Future<void> stopLiveview() async {
    await call('stopLiveview');
  }

  @override
  Future<List<String>> takePicture() async {
    final result = await call('actTakePicture');
    final urls = result['result'] as List<dynamic>;
    return urls.map((e) => e.toString()).toList();
  }

  @override
  Future<CameraEvent> getEvent() async {
    final result = await call('getEvent', [true], '1.2');
    return CameraEvent.fromJson(result['result'] as Map<String, dynamic>? ?? {});
  }

  @override
  Future<void> setShootMode(String mode) async {
    await call('setShootMode', [mode]);
  }

  @override
  Future<String> getShootMode() async {
    final result = await call('getShootMode');
    return (result['result'] as List<dynamic>)[0].toString();
  }

  Future<void> startMovieRec() async {
    await call('startMovieRec');
  }

  Future<void> stopMovieRec() async {
    await call('stopMovieRec');
  }

  @override
  Future<List<String>> getContentList() async {
    final schemeResult = await call('getSchemeList', [], '1.0', avContentEndpoint);
    final schemes = (schemeResult['result'] as List<dynamic>)[0] as List<dynamic>;
    final storage = schemes.firstWhere(
      (s) => s['scheme'] == 'storage',
      orElse: () => null,
    );
    if (storage == null) return [];
    final sourceResult = await call(
      'getSourceList',
      [{'scheme': 'storage'}],
      '1.0',
      avContentEndpoint,
    );
    final sources = (sourceResult['result'] as List<dynamic>)[0] as List<dynamic>;
    if (sources.isEmpty) return [];
    final source = sources[0];
    final contentResult = await call(
      'getContentList',
      [
        {'source': source['source']},
        {'view': 'date'},
        {'sort': 'descending'},
        {'offset': 0},
        {'count': 100},
      ],
      '1.0',
      avContentEndpoint,
    );
    final items = (contentResult['result'] as List<dynamic>)[1] as List<dynamic>;
    return items
        .where((i) => i['content'] != null && i['content']['url'] != null)
        .map((i) => (i['content'] as Map<String, dynamic>)['url'].toString())
        .toList();
  }

  @override
  Future<void> setExposureParams({String? iso, String? aperture, String? shutter}) async {
    if (iso != null) await call('setIsoSpeedRate', [iso]);
    if (aperture != null) await call('setFNumber', [aperture]);
    if (shutter != null) await call('setShutterSpeed', [shutter]);
  }

  Future<String> getIsoSpeedRate() async {
    final r = await call('getIsoSpeedRate');
    return (r['result'] as List<dynamic>)[0].toString();
  }

  Future<String> getFNumber() async {
    final r = await call('getFNumber');
    return (r['result'] as List<dynamic>)[0].toString();
  }

  Future<String> getShutterSpeed() async {
    final r = await call('getShutterSpeed');
    return (r['result'] as List<dynamic>)[0].toString();
  }
}
