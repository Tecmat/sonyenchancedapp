import '../services/camera_transport.dart';

enum CameraBrand { sony, canon, nikon, fujifilm, panasonic, omSystem }

extension CameraBrandLabel on CameraBrand {
  String get label {
    switch (this) {
      case CameraBrand.sony: return 'Sony';
      case CameraBrand.canon: return 'Canon';
      case CameraBrand.nikon: return 'Nikon';
      case CameraBrand.fujifilm: return 'Fujifilm';
      case CameraBrand.panasonic: return 'Panasonic';
      case CameraBrand.omSystem: return 'OM System';
    }
  }
}

class SupportedCamera {
  final String modelCode;
  final String displayName;
  final CameraBrand brand;
  final CameraProtocol protocol;
  final bool liveview;
  final bool remoteShutter;
  final bool contentBrowse;
  final bool manualExposure;
  final bool movieControl;
  final String notes;

  const SupportedCamera({
    required this.modelCode,
    required this.displayName,
    required this.brand,
    required this.protocol,
    this.liveview = true,
    this.remoteShutter = true,
    this.contentBrowse = true,
    this.manualExposure = true,
    this.movieControl = true,
    this.notes = '',
  });
}

class CameraRegistry {
  static const List<SupportedCamera> all = [
    // Sony — Wi-Fi legacy Camera Remote API
    SupportedCamera(modelCode: 'ILCE-7M3', displayName: 'Alpha 7 III', brand: CameraBrand.sony, protocol: CameraProtocol.legacyWifi),
    SupportedCamera(modelCode: 'ILCE-7RM3', displayName: 'Alpha 7R III', brand: CameraBrand.sony, protocol: CameraProtocol.legacyWifi),
    SupportedCamera(modelCode: 'ILCE-7SM2', displayName: 'Alpha 7S II', brand: CameraBrand.sony, protocol: CameraProtocol.legacyWifi),
    SupportedCamera(modelCode: 'ILCE-7M2', displayName: 'Alpha 7 II', brand: CameraBrand.sony, protocol: CameraProtocol.legacyWifi),
    SupportedCamera(modelCode: 'ILCE-9', displayName: 'Alpha 9', brand: CameraBrand.sony, protocol: CameraProtocol.legacyWifi),
    SupportedCamera(modelCode: 'ILCE-6300', displayName: 'Alpha 6300', brand: CameraBrand.sony, protocol: CameraProtocol.legacyWifi),
    SupportedCamera(modelCode: 'ILCE-6400', displayName: 'Alpha 6400', brand: CameraBrand.sony, protocol: CameraProtocol.legacyWifi),
    SupportedCamera(modelCode: 'ILCE-6500', displayName: 'Alpha 6500', brand: CameraBrand.sony, protocol: CameraProtocol.legacyWifi),
    SupportedCamera(modelCode: 'ILCE-6600', displayName: 'Alpha 6600', brand: CameraBrand.sony, protocol: CameraProtocol.legacyWifi),
    SupportedCamera(modelCode: 'DSC-RX100M4', displayName: 'RX100 IV', brand: CameraBrand.sony, protocol: CameraProtocol.legacyWifi),
    SupportedCamera(modelCode: 'DSC-RX100M5', displayName: 'RX100 V', brand: CameraBrand.sony, protocol: CameraProtocol.legacyWifi),
    SupportedCamera(modelCode: 'DSC-RX100M6', displayName: 'RX100 VI', brand: CameraBrand.sony, protocol: CameraProtocol.legacyWifi),
    SupportedCamera(modelCode: 'DSC-RX100M7', displayName: 'RX100 VII', brand: CameraBrand.sony, protocol: CameraProtocol.legacyWifi),
    SupportedCamera(modelCode: 'DSC-RX10M2', displayName: 'RX10 II', brand: CameraBrand.sony, protocol: CameraProtocol.legacyWifi),
    SupportedCamera(modelCode: 'DSC-RX10M3', displayName: 'RX10 III', brand: CameraBrand.sony, protocol: CameraProtocol.legacyWifi),
    SupportedCamera(modelCode: 'DSC-RX10M4', displayName: 'RX10 IV', brand: CameraBrand.sony, protocol: CameraProtocol.legacyWifi),
    SupportedCamera(modelCode: 'DSC-ZV1', displayName: 'ZV-1', brand: CameraBrand.sony, protocol: CameraProtocol.legacyWifi),
    SupportedCamera(modelCode: 'ILCE-7C', displayName: 'Alpha 7C', brand: CameraBrand.sony, protocol: CameraProtocol.legacyWifi, manualExposure: false),
    SupportedCamera(modelCode: 'DSC-ZV-E10', displayName: 'ZV-E10', brand: CameraBrand.sony, protocol: CameraProtocol.legacyWifi),

    // Sony — modern (2021+), need native CR SDK via USB
    SupportedCamera(modelCode: 'ILCE-1', displayName: 'Alpha 1', brand: CameraBrand.sony, protocol: CameraProtocol.crSdkNative),
    SupportedCamera(modelCode: 'ILCE-9M3', displayName: 'Alpha 9 III', brand: CameraBrand.sony, protocol: CameraProtocol.crSdkNative),
    SupportedCamera(modelCode: 'ILCE-7RM5', displayName: 'Alpha 7R V', brand: CameraBrand.sony, protocol: CameraProtocol.crSdkNative),
    SupportedCamera(modelCode: 'ILCE-7RM4A', displayName: 'Alpha 7R IVa', brand: CameraBrand.sony, protocol: CameraProtocol.crSdkNative),
    SupportedCamera(modelCode: 'ILCE-7M4', displayName: 'Alpha 7 IV', brand: CameraBrand.sony, protocol: CameraProtocol.crSdkNative),
    SupportedCamera(modelCode: 'ILCE-7SM3', displayName: 'Alpha 7S III', brand: CameraBrand.sony, protocol: CameraProtocol.crSdkNative),
    SupportedCamera(modelCode: 'ILCE-7CR', displayName: 'Alpha 7CR', brand: CameraBrand.sony, protocol: CameraProtocol.crSdkNative),
    SupportedCamera(modelCode: 'ILCE-7CM2', displayName: 'Alpha 7C II', brand: CameraBrand.sony, protocol: CameraProtocol.crSdkNative),
    SupportedCamera(modelCode: 'ILCE-6700', displayName: 'Alpha 6700', brand: CameraBrand.sony, protocol: CameraProtocol.crSdkNative),
    SupportedCamera(modelCode: 'ILME-FX3', displayName: 'FX3', brand: CameraBrand.sony, protocol: CameraProtocol.crSdkNative),
    SupportedCamera(modelCode: 'ILME-FX30', displayName: 'FX30', brand: CameraBrand.sony, protocol: CameraProtocol.crSdkNative),
    SupportedCamera(modelCode: 'DSC-ZV-E1', displayName: 'ZV-E1', brand: CameraBrand.sony, protocol: CameraProtocol.crSdkNative),
    SupportedCamera(modelCode: 'DSC-ZV1M2', displayName: 'ZV-1 II', brand: CameraBrand.sony, protocol: CameraProtocol.crSdkNative),
    SupportedCamera(modelCode: 'ILX-LR1', displayName: 'ILX-LR1', brand: CameraBrand.sony, protocol: CameraProtocol.crSdkNative),

    // Sony — 1st gen: USB PTP only, no Wi-Fi remote
    SupportedCamera(modelCode: 'ILCE-7', displayName: 'Alpha 7', brand: CameraBrand.sony, protocol: CameraProtocol.usbPtp, notes: 'USB only (PTP) — no Wi-Fi remote on this model'),
    SupportedCamera(modelCode: 'ILCE-7R', displayName: 'Alpha 7R', brand: CameraBrand.sony, protocol: CameraProtocol.usbPtp, notes: 'USB only (PTP) — no Wi-Fi remote on this model'),
    SupportedCamera(modelCode: 'ILCE-7S', displayName: 'Alpha 7S', brand: CameraBrand.sony, protocol: CameraProtocol.usbPtp, notes: 'USB only (PTP) — no Wi-Fi remote on this model'),

    // Fujifilm — Wi-Fi HTTP API
    SupportedCamera(modelCode: 'X-T4', displayName: 'Fujifilm X-T4', brand: CameraBrand.fujifilm, protocol: CameraProtocol.fujifilmWifi),
    SupportedCamera(modelCode: 'X-T5', displayName: 'Fujifilm X-T5', brand: CameraBrand.fujifilm, protocol: CameraProtocol.fujifilmWifi),
    SupportedCamera(modelCode: 'X-S10', displayName: 'Fujifilm X-S10', brand: CameraBrand.fujifilm, protocol: CameraProtocol.fujifilmWifi),
    SupportedCamera(modelCode: 'X-S20', displayName: 'Fujifilm X-S20', brand: CameraBrand.fujifilm, protocol: CameraProtocol.fujifilmWifi),
    SupportedCamera(modelCode: 'X-H2', displayName: 'Fujifilm X-H2', brand: CameraBrand.fujifilm, protocol: CameraProtocol.fujifilmWifi),
    SupportedCamera(modelCode: 'X100VI', displayName: 'Fujifilm X100VI', brand: CameraBrand.fujifilm, protocol: CameraProtocol.fujifilmWifi),
    SupportedCamera(modelCode: 'GFX100S', displayName: 'Fujifilm GFX100S', brand: CameraBrand.fujifilm, protocol: CameraProtocol.fujifilmWifi),

    // Canon — USB PTP only (no open Wi-Fi protocol)
    SupportedCamera(modelCode: 'EOS-4000D', displayName: 'Canon EOS 4000D', brand: CameraBrand.canon, protocol: CameraProtocol.usbPtp, notes: 'USB only — this model has no Wi-Fi'),
    SupportedCamera(modelCode: 'EOS-250D', displayName: 'Canon EOS 250D', brand: CameraBrand.canon, protocol: CameraProtocol.usbPtp, notes: 'USB recommended — Wi-Fi protocol proprietary'),
    SupportedCamera(modelCode: 'EOS-R6', displayName: 'Canon EOS R6', brand: CameraBrand.canon, protocol: CameraProtocol.usbPtp, notes: 'USB recommended — Wi-Fi protocol proprietary'),
    SupportedCamera(modelCode: 'EOS-R50', displayName: 'Canon EOS R50', brand: CameraBrand.canon, protocol: CameraProtocol.usbPtp, notes: 'USB recommended — Wi-Fi protocol proprietary'),

    // Nikon — USB PTP/SDK
    SupportedCamera(modelCode: 'Z6III', displayName: 'Nikon Z6 III', brand: CameraBrand.nikon, protocol: CameraProtocol.usbPtp, notes: 'USB (PTP/Nikon SDK)'),
    SupportedCamera(modelCode: 'Z8', displayName: 'Nikon Z8', brand: CameraBrand.nikon, protocol: CameraProtocol.usbPtp, notes: 'USB (PTP/Nikon SDK)'),
    SupportedCamera(modelCode: 'Z50', displayName: 'Nikon Z50', brand: CameraBrand.nikon, protocol: CameraProtocol.usbPtp, notes: 'USB (PTP/Nikon SDK)'),

    // Panasonic — Wi-Fi HTTP API on some models
    SupportedCamera(modelCode: 'DC-S5M2', displayName: 'Lumix S5 II', brand: CameraBrand.panasonic, protocol: CameraProtocol.usbPtp, notes: 'USB recommended'),
    SupportedCamera(modelCode: 'DC-G9M2', displayName: 'Lumix G9 II', brand: CameraBrand.panasonic, protocol: CameraProtocol.usbPtp, notes: 'USB recommended'),

    // OM System — Wi-Fi HTTP API
    SupportedCamera(modelCode: 'OM-1', displayName: 'OM System OM-1', brand: CameraBrand.omSystem, protocol: CameraProtocol.usbPtp, notes: 'USB recommended'),
  ];

  static List<SupportedCamera> byBrand(CameraBrand brand) =>
      all.where((c) => c.brand == brand).toList();

  static SupportedCamera? findByModelCode(String code) {
    for (final c in all) {
      if (c.modelCode == code) return c;
    }
    return null;
  }
}
