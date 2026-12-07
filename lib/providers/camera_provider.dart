import 'dart:async';
import 'package:flutter/foundation.dart';
import '../models/camera_event.dart';
import '../models/camera_info.dart';
import '../services/liveview_service.dart';
import '../services/sony_camera_api.dart';

enum ConnectionStatus { disconnected, connecting, connected, error }

class CameraProvider extends ChangeNotifier {
  final SonyCameraApi api;
  CameraProvider({SonyCameraApi? api}) : api = api ?? SonyCameraApi();

  ConnectionStatus _status = ConnectionStatus.disconnected;
  CameraInfo? _cameraInfo;
  String? _errorMessage;
  LiveviewService? _liveview;
  StreamSubscription<LiveviewFrame>? _liveviewSub;
  LiveviewFrame? _currentFrame;
  bool _liveviewActive = false;
  CameraEvent? _lastEvent;
  final List<String> _capturedImages = [];

  ConnectionStatus get status => _status;
  CameraInfo? get cameraInfo => _cameraInfo;
  String? get errorMessage => _errorMessage;
  LiveviewFrame? get currentFrame => _currentFrame;
  bool get liveviewActive => _liveviewActive;
  CameraEvent? get lastEvent => _lastEvent;
  List<String> get capturedImages => List.unmodifiable(_capturedImages);

  Future<bool> connect({String? host}) async {
    _status = ConnectionStatus.connecting;
    _errorMessage = null;
    notifyListeners();

    try {
      final probe = host != null ? SonyCameraApi(host: host) : api;
      final alive = await probe.ping();
      if (!alive) {
        _status = ConnectionStatus.error;
        _errorMessage = 'Camera not reachable. Check Wi-Fi connection (DIRECT-xxxx network).';
        notifyListeners();
        return false;
      }
      final apis = await probe.getAvailableApiList();
      final appInfo = await probe.getApplicationInfo();
      _cameraInfo = CameraInfo.fromJson(appInfo, apis);
      _status = ConnectionStatus.connected;
      notifyListeners();
      return true;
    } catch (e) {
      _status = ConnectionStatus.error;
      _errorMessage = e.toString();
      notifyListeners();
      return false;
    }
  }

  void disconnect() {
    stopLiveview();
    _status = ConnectionStatus.disconnected;
    _cameraInfo = null;
    _errorMessage = null;
    _capturedImages.clear();
    notifyListeners();
  }

  Future<void> startLiveview() async {
    if (_liveviewActive) return;
    try {
      final url = await api.startLiveview();
      _liveview = LiveviewService(url);
      _liveviewSub = _liveview!.start().listen((frame) {
        _currentFrame = frame;
        notifyListeners();
      });
      _liveviewActive = true;
      notifyListeners();
    } catch (e) {
      _errorMessage = 'Liveview failed: $e';
      notifyListeners();
    }
  }

  Future<void> stopLiveview() async {
    await _liveviewSub?.cancel();
    _liveviewSub = null;
    _liveview?.stop();
    _liveview = null;
    _liveviewActive = false;
    _currentFrame = null;
    try {
      await api.stopLiveview();
    } catch (_) {}
    notifyListeners();
  }

  Future<void> takePicture() async {
    try {
      final urls = await api.actTakePicture();
      _capturedImages.addAll(urls);
      notifyListeners();
    } catch (e) {
      _errorMessage = 'Capture failed: $e';
      notifyListeners();
    }
  }

  Future<void> pollEvent() async {
    try {
      final raw = await api.getEvent();
      _lastEvent = CameraEvent.fromJson(raw);
      notifyListeners();
    } catch (_) {}
  }

  Future<void> setShootMode(String mode) async {
    try {
      await api.setShootMode(mode);
      await pollEvent();
    } catch (e) {
      _errorMessage = e.toString();
      notifyListeners();
    }
  }
}
