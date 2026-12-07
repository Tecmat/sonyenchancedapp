import 'dart:convert';
import 'package:http/http.dart' as http;

class SonyCameraException implements Exception {
  final String message;
  final int? errorCode;
  SonyCameraException(this.message, {this.errorCode});

  @override
  String toString() => 'SonyCameraException: $message (code: $errorCode)';
}

class SonyCameraApi {
  static const String defaultCameraIp = '192.168.122.1';
  static const String cameraEndpoint = '/sony/camera';
  static const Duration defaultTimeout = Duration(seconds: 10);

  final String host;
  int _id = 0;

  SonyCameraApi({this.host = defaultCameraIp});

  String get baseUrl => 'http://$host:8080';

  Future<Map<String, dynamic>> call(
    String method, [
    List<dynamic> params = const [],
    String version = '1.0',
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
            Uri.parse('$baseUrl$cameraEndpoint'),
            headers: {'Content-Type': 'application/json'},
            body: body,
          )
          .timeout(defaultTimeout);

      final decoded = jsonDecode(response.body) as Map<String, dynamic>;

      if (decoded.containsKey('error')) {
        final err = decoded['error'] as List<dynamic>;
        throw SonyCameraException(
          err[1].toString(),
          errorCode: err[0] as int?,
        );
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

  Future<Map<String, dynamic>> getApplicationInfo() async {
    final result = await call('getApplicationInfo');
    return result['result'] as Map<String, dynamic>? ?? {};
  }

  Future<String> startLiveview() async {
    final result = await call('startLiveview');
    final urls = result['result'] as List<dynamic>;
    return urls[0].toString();
  }

  Future<void> stopLiveview() async {
    await call('stopLiveview');
  }

  Future<List<String>> actTakePicture() async {
    final result = await call('actTakePicture');
    final urls = result['result'] as List<dynamic>;
    return urls.map((e) => e.toString()).toList();
  }

  Future<Map<String, dynamic>> getEvent({bool longPolling = true}) async {
    final result = await call(
      'getEvent',
      [longPolling],
      '1.2',
    );
    return result['result'] as Map<String, dynamic>? ?? {};
  }

  Future<void> setShootMode(String mode) async {
    await call('setShootMode', [mode]);
  }

  Future<String> getShootMode() async {
    final result = await call('getShootMode');
    return (result['result'] as List<dynamic>)[0].toString();
  }

  Future<void> startRecMode() async {
    await call('startRecMode');
  }

  Future<void> stopRecMode() async {
    await call('stopRecMode');
  }

  Future<bool> ping() async {
    try {
      await call('getVersions');
      return true;
    } catch (_) {
      return false;
    }
  }
}
