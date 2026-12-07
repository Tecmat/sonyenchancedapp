import 'package:flutter/services.dart';
import '../models/camera_event.dart';
import '../models/camera_info.dart';
import 'camera_transport.dart';

class NativeUsbTransport implements CameraTransport {
  static const MethodChannel _channel = MethodChannel('com.tecmat.sonyenhancedapp/usb_ptp');

  final CameraProtocol _protocol;

  NativeUsbTransport({CameraProtocol protocol = CameraProtocol.usbPtp})
      : _protocol = protocol;

  @override
  CameraProtocol get protocol => _protocol;

  @override
  String get host => 'usb';

  bool get available => false;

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
  Future<bool> ping() async => (await _invoke<bool>('ping')) ?? false;

  @override
  Future<CameraInfo> getCameraInfo() async {
    final model = await _invoke<String>('getModel');
    return CameraInfo(
      modelName: model ?? 'USB Camera',
      apiVersion: 'ptp',
      availableApis: const [],
    );
  }

  @override
  Future<String> startLiveview() async {
    final url = await _invoke<String>('startLiveview');
    if (url == null) throw UnimplementedError('Native USB plugin not installed');
    return url;
  }

  @override
  Future<void> stopLiveview() async { await _invoke('stopLiveview'); }

  @override
  Future<List<String>> takePicture() async {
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
    final list = await _invoke<List<dynamic>>('getContentList');
    return list?.map((e) => e.toString()).toList() ?? [];
  }

  @override
  Future<void> setExposureParams({String? iso, String? aperture, String? shutter}) async {
    await _invoke('setExposure', {'iso': iso, 'aperture': aperture, 'shutter': shutter});
  }
}
