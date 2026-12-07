import 'dart:convert';
import 'package:http/http.dart' as http;
import '../models/camera_event.dart';
import '../models/camera_info.dart';
import 'camera_transport.dart';

class GenericWifiApi implements CameraTransport {
  @override
  final CameraProtocol protocol;
  @override
  final String host;
  final String infoPath;
  final String liveviewPath;
  final String shutterPath;
  final String contentsPath;
  final String modelKey;

  GenericWifiApi({
    required this.protocol,
    required this.host,
    required this.infoPath,
    required this.liveviewPath,
    required this.shutterPath,
    required this.contentsPath,
    this.modelKey = 'model',
  });

  String get baseUrl => 'http://$host';

  Future<Map<String, dynamic>> _get(String path) async {
    final r = await http.get(Uri.parse('$baseUrl$path')).timeout(const Duration(seconds: 10));
    if (r.statusCode != 200) throw Exception('HTTP ${r.statusCode} on $path');
    return jsonDecode(r.body) as Map<String, dynamic>;
  }

  Future<Map<String, dynamic>> _post(String path, Map<String, dynamic> body) async {
    final r = await http.post(
      Uri.parse('$baseUrl$path'),
      headers: {'Content-Type': 'application/json'},
      body: jsonEncode(body),
    ).timeout(const Duration(seconds: 10));
    if (r.statusCode >= 400) throw Exception('HTTP ${r.statusCode} on $path');
    return r.body.isEmpty ? {} : jsonDecode(r.body) as Map<String, dynamic>;
  }

  @override
  Future<bool> ping() async {
    try { await _get(infoPath); return true; } catch (_) { return false; }
  }

  @override
  Future<CameraInfo> getCameraInfo() async {
    final info = await _get(infoPath);
    return CameraInfo.fromJson({
      'modelName': info[modelKey]?.toString() ?? protocol.label,
      'apiVersion': '1.0',
    }, const []);
  }

  @override
  Future<String> startLiveview() async {
    final r = await _get(liveviewPath);
    final url = r['url']?.toString() ?? r['liveviewUrl']?.toString();
    if (url == null) throw Exception('No liveview URL');
    return url.startsWith('http') ? url : '$baseUrl$url';
  }

  @override
  Future<void> stopLiveview() async {}

  @override
  Future<List<String>> takePicture() async {
    final r = await _post(shutterPath, {'action': 'full'});
    final url = r['url']?.toString();
    return url != null ? [url] : [];
  }

  @override
  Future<CameraEvent> getEvent() async {
    try {
      final r = await _get(infoPath);
      return CameraEvent.fromJson({'cameraStatus': r['status']?.toString()});
    } catch (_) { return const CameraEvent(); }
  }

  @override
  Future<void> setShootMode(String mode) async {
    await _post('/shootmode', {'mode': mode});
  }

  @override
  Future<String> getShootMode() async => 'auto';

  @override
  Future<List<String>> getContentList() async {
    try {
      final r = await _get(contentsPath);
      final list = r['contents'] as List<dynamic>? ?? r['files'] as List<dynamic>? ?? [];
      return list.map((e) => (e is Map ? e['url'].toString() : e.toString())).toList();
    } catch (_) { return []; }
  }

  @override
  Future<void> setExposureParams({String? iso, String? aperture, String? shutter}) async {}
}

class PanasonicWifiApi extends GenericWifiApi {
  PanasonicWifiApi({String host = '192.168.1.1'})
      : super(
          protocol: CameraProtocol.panasonicWifi,
          host: host,
          infoPath: '/cam.cgi?mode=getinfo',
          liveviewPath: '/cam.cgi?mode=getliveview',
          shutterPath: '/cam.cgi?mode=rec',
          contentsPath: '/cam.cgi?mode=getfilelist',
        );
}

class OmSystemWifiApi extends GenericWifiApi {
  OmSystemWifiApi({String host = '192.168.1.1'})
      : super(
          protocol: CameraProtocol.omSystemWifi,
          host: host,
          infoPath: '/api/info',
          liveviewPath: '/api/liveview',
          shutterPath: '/api/shutter',
          contentsPath: '/api/contents',
        );
}
