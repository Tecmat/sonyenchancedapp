import '../models/camera_event.dart';
import '../models/camera_info.dart';

enum CameraProtocol { legacyWifi, crSdkNative, usbPtp, fujifilmWifi }

extension CameraProtocolLabel on CameraProtocol {
  String get label {
    switch (this) {
      case CameraProtocol.legacyWifi: return 'Wi-Fi';
      case CameraProtocol.crSdkNative: return 'USB (CR SDK)';
      case CameraProtocol.usbPtp: return 'USB (PTP)';
      case CameraProtocol.fujifilmWifi: return 'Wi-Fi';
    }
  }

  bool get isWifi => this == CameraProtocol.legacyWifi || this == CameraProtocol.fujifilmWifi;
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
