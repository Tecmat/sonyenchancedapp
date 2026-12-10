import '../models/camera_event.dart';
import '../models/camera_info.dart';

enum CameraProtocol { legacyWifi, crSdkNative, usbPtp, fujifilmWifi, panasonicWifi, omSystemWifi }

extension CameraProtocolLabel on CameraProtocol {
  String get label {
    switch (this) {
      case CameraProtocol.legacyWifi: return 'Sony Wi-Fi';
      case CameraProtocol.fujifilmWifi: return 'Fujifilm Wi-Fi';
      case CameraProtocol.panasonicWifi: return 'Panasonic Wi-Fi';
      case CameraProtocol.omSystemWifi: return 'OM System Wi-Fi';
      case CameraProtocol.crSdkNative: return 'Sony USB (CR SDK)';
      case CameraProtocol.usbPtp: return 'USB (PTP)';
    }
  }

  bool get isWifi => this != CameraProtocol.crSdkNative && this != CameraProtocol.usbPtp;
}

abstract class CameraTransport {
  CameraProtocol get protocol;
  String get host;

  Future<bool> ping();
  Future<CameraInfo> getCameraInfo();
  Future<String> startLiveview();
  Future<void> stopLiveview();
  Future<List<String>> takePicture();
  Future<CameraEvent> getEvent();
  Future<void> setShootMode(String mode);
  Future<String> getShootMode();
  Future<List<String>> getContentList();
  Future<void> setExposureParams({String? iso, String? aperture, String? shutter});
}
