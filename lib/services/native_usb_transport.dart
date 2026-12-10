import 'dart:io';
import 'package:flutter/services.dart';
import '../models/camera_event.dart';
import '../models/camera_info.dart';
import 'camera_transport.dart';
import 'gphoto2_ffi.dart';

class NativeUsbTransport implements CameraTransport {
  static const MethodChannel _channel = MethodChannel('com.tecmat.sonyenhancedapp/usb_ptp');

  final CameraProtocol _protocol;
  GPhoto2? _gphoto;

  NativeUsbTransport({CameraProtocol protocol = CameraProtocol.usbPtp})
      : _protocol = protocol {
    if (Platform.isLinux || Platform.isMacOS) {
      _gphoto = GPhoto2.tryLoad();
    }
  }

  @override
  CameraProtocol get protocol => _protocol;

  @override
  String get host => 'usb';

  bool get ffiAvailable => _gphoto != null;

  Future<T?> _invoke<T>(String method, [Map<String, dynamic>? args]) async {
    try {
      return await _channel.invokeMethod<T>(method, args);
    } on MissingPluginException {
      return null;
    } on PlatformException {
      return null;
    }
  }

  @override
  Future<bool> ping() async {
    if (_gphoto != null) return _gphoto!.ping();
    return (await _invoke<bool>('ping')) ?? false;
  }

  @override
  Future<CameraInfo> getCameraInfo() async {
    if (_gphoto != null) {
      final model = await _gphoto!.getModelName();
      return CameraInfo(modelName: model, apiVersion: 'ptp/gphoto2', availableApis: const ['capture', 'list']);
    }
    final model = await _invoke<String>('getModel');
    return CameraInfo(modelName: model ?? 'USB Camera', apiVersion: 'ptp', availableApis: const []);
  }

  @override
  Future<String> startLiveview() async {
    final url = await _invoke<String>('startLiveview');
    if (url == null) {
      throw UnimplementedError('Liveview via USB requires camera-specific driver; capture-only mode active');
    }
    return url;
  }

  @override
  Future<void> stopLiveview() async { await _invoke('stopLiveview'); }

  @override
  Future<List<String>> takePicture() async {
    if (_gphoto != null) {
      await _gphoto!.takePicture();
      final files = await _gphoto!.listFiles();
      return files.isNotEmpty ? [files.last] : [];
    }
    final urls = await _invoke<List<dynamic>>('takePicture');
    return urls?.map((e) => e.toString()).toList() ?? [];
  }

  @override
  Future<CameraEvent> getEvent() async => const CameraEvent();

  @override
  Future<void> setShootMode(String mode) async { await _invoke('setShootMode', {'mode': mode}); }

  @override
  Future<String> getShootMode() async => (await _invoke<String>('getShootMode')) ?? 'P';

  @override
  Future<List<String>> getContentList() async {
    if (_gphoto != null) return _gphoto!.listFiles();
    final list = await _invoke<List<dynamic>>('getContentList');
    return list?.map((e) => e.toString()).toList() ?? [];
  }

  @override
  Future<void> setExposureParams({String? iso, String? aperture, String? shutter}) async {
    await _invoke('setExposure', {'iso': iso, 'aperture': aperture, 'shutter': shutter});
  }
}
