import 'dart:async';
import 'package:flutter/foundation.dart';
import '../models/camera_event.dart';
import '../models/camera_info.dart';
import '../models/supported_camera.dart';
import '../services/camera_transport.dart';
import '../services/fujifilm_camera_api.dart';
import '../services/generic_wifi_api.dart';
import '../services/legacy_camera_api.dart';
import '../services/liveview_service.dart';
import '../services/native_usb_transport.dart';

enum ConnectionStatus { disconnected, connecting, connected, error, usbRequired }

class CameraProvider extends ChangeNotifier {
  CameraTransport? _transport;
  CameraProvider({CameraTransport? transport}) : _transport = transport;

  ConnectionStatus _status = ConnectionStatus.disconnected;
  CameraInfo? _cameraInfo;
  SupportedCamera? _detectedModel;
  String? _errorMessage;
  LiveviewService? _liveview;
  StreamSubscription<LiveviewFrame>? _liveviewSub;
  LiveviewFrame? _currentFrame;
  bool _liveviewActive = false;
  CameraEvent? _lastEvent;
  final List<String> _capturedImages = [];

  CameraTransport? get transport => _transport;
  ConnectionStatus get status => _status;
  CameraInfo? get cameraInfo => _cameraInfo;
  SupportedCamera? get detectedModel => _detectedModel;
  String? get errorMessage => _errorMessage;
  LiveviewFrame? get currentFrame => _currentFrame;
  bool get liveviewActive => _liveviewActive;
  CameraEvent? get lastEvent => _lastEvent;
  List<String> get capturedImages => List.unmodifiable(_capturedImages);

  static CameraTransport createTransport(CameraProtocol protocol, String host) {
    switch (protocol) {
      case CameraProtocol.legacyWifi:
        return LegacyCameraApi(host: host);
      case CameraProtocol.fujifilmWifi:
        return FujifilmCameraApi(host: host);
      case CameraProtocol.panasonicWifi:
        return PanasonicWifiApi(host: host);
      case CameraProtocol.omSystemWifi:
        return OmSystemWifiApi(host: host);
      case CameraProtocol.crSdkNative:
        return NativeUsbTransport(protocol: CameraProtocol.crSdkNative);
      case CameraProtocol.usbPtp:
        return NativeUsbTransport(protocol: CameraProtocol.usbPtp);
    }
  }

  Future<bool> connect({
    CameraProtocol protocol = CameraProtocol.legacyWifi,
    String? host,
  }) async {
    _status = ConnectionStatus.connecting;
    _errorMessage = null;
    notifyListeners();

    final resolvedHost = host ?? _defaultHostFor(protocol);
    _transport = createTransport(protocol, resolvedHost);

    if (!protocol.isWifi) {
      _status = ConnectionStatus.usbRequired;
      _errorMessage = 'This model requires a USB connection (native PTP plugin). Wi-Fi remote is not available on ${_transport!.protocol.label}.';
      notifyListeners();
      return false;
    }

    try {
      final alive = await _transport!.ping();
      if (!alive) {
        _status = ConnectionStatus.error;
        _errorMessage = 'Camera not reachable at $resolvedHost. Join the camera Wi-Fi network first.';
        notifyListeners();
        return false;
      }
      _cameraInfo = await _transport!.getCameraInfo();
      _detectedModel = CameraRegistry.findByModelCode(_cameraInfo!.modelName);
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

  static String _defaultHostFor(CameraProtocol protocol) {
    switch (protocol) {
      case CameraProtocol.legacyWifi: return LegacyCameraApi.defaultCameraIp;
      case CameraProtocol.fujifilmWifi: return FujifilmCameraApi.defaultCameraIp;
      case CameraProtocol.panasonicWifi: return '192.168.1.1';
      case CameraProtocol.omSystemWifi: return '192.168.1.1';
      case CameraProtocol.crSdkNative:
      case CameraProtocol.usbPtp: return 'usb';
    }
  }

  void disconnect() {
    stopLiveview();
    _status = ConnectionStatus.disconnected;
    _cameraInfo = null;
    _detectedModel = null;
    _errorMessage = null;
    _capturedImages.clear();
    notifyListeners();
  }

  Future<void> startLiveview() async {
    if (_liveviewActive || _transport == null) return;
    try {
      final url = await _transport!.startLiveview();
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
    try { await _transport?.stopLiveview(); } catch (_) {}
    notifyListeners();
  }

  Future<void> takePicture() async {
    if (_transport == null) return;
    try {
      final urls = await _transport!.takePicture();
      _capturedImages.addAll(urls);
      notifyListeners();
    } catch (e) {
      _errorMessage = 'Capture failed: $e';
      notifyListeners();
    }
  }

  Future<void> pollEvent() async {
    if (_transport == null) return;
    try {
      _lastEvent = await _transport!.getEvent();
      notifyListeners();
    } catch (_) {}
  }

  Future<void> setShootMode(String mode) async {
    if (_transport == null) return;
    try {
      await _transport!.setShootMode(mode);
      await pollEvent();
    } catch (e) {
      _errorMessage = e.toString();
      notifyListeners();
    }
  }

  Future<List<String>> browseContent() async {
    if (_transport == null) return [];
    try {
      return await _transport!.getContentList();
    } catch (_) {
      return [];
    }
  }
}
