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
    // ── Sony — Wi-Fi legacy Camera Remote API (2014–2021) ──
    SupportedCamera(modelCode: 'ILCE-7M3', displayName: 'Alpha 7 III', brand: CameraBrand.sony, protocol: CameraProtocol.legacyWifi),
    SupportedCamera(modelCode: 'ILCE-7RM3', displayName: 'Alpha 7R III', brand: CameraBrand.sony, protocol: CameraProtocol.legacyWifi),
    SupportedCamera(modelCode: 'ILCE-7SM3', displayName: 'Alpha 7S III (Wi-Fi fallback)', brand: CameraBrand.sony, protocol: CameraProtocol.legacyWifi, notes: 'Prefer USB CR SDK'),
    SupportedCamera(modelCode: 'ILCE-7SM2', displayName: 'Alpha 7S II', brand: CameraBrand.sony, protocol: CameraProtocol.legacyWifi),
    SupportedCamera(modelCode: 'ILCE-7M2', displayName: 'Alpha 7 II', brand: CameraBrand.sony, protocol: CameraProtocol.legacyWifi),
    SupportedCamera(modelCode: 'ILCE-7RM2', displayName: 'Alpha 7R II', brand: CameraBrand.sony, protocol: CameraProtocol.legacyWifi),
    SupportedCamera(modelCode: 'ILCE-9', displayName: 'Alpha 9', brand: CameraBrand.sony, protocol: CameraProtocol.legacyWifi),
    SupportedCamera(modelCode: 'ILCE-6000', displayName: 'Alpha 6000', brand: CameraBrand.sony, protocol: CameraProtocol.legacyWifi),
    SupportedCamera(modelCode: 'ILCE-6300', displayName: 'Alpha 6300', brand: CameraBrand.sony, protocol: CameraProtocol.legacyWifi),
    SupportedCamera(modelCode: 'ILCE-6400', displayName: 'Alpha 6400', brand: CameraBrand.sony, protocol: CameraProtocol.legacyWifi),
    SupportedCamera(modelCode: 'ILCE-6500', displayName: 'Alpha 6500', brand: CameraBrand.sony, protocol: CameraProtocol.legacyWifi),
    SupportedCamera(modelCode: 'ILCE-6600', displayName: 'Alpha 6600', brand: CameraBrand.sony, protocol: CameraProtocol.legacyWifi),
    SupportedCamera(modelCode: 'DSC-RX100M3', displayName: 'RX100 III', brand: CameraBrand.sony, protocol: CameraProtocol.legacyWifi),
    SupportedCamera(modelCode: 'DSC-RX100M4', displayName: 'RX100 IV', brand: CameraBrand.sony, protocol: CameraProtocol.legacyWifi),
    SupportedCamera(modelCode: 'DSC-RX100M5', displayName: 'RX100 V', brand: CameraBrand.sony, protocol: CameraProtocol.legacyWifi),
    SupportedCamera(modelCode: 'DSC-RX100M5A', displayName: 'RX100 VA', brand: CameraBrand.sony, protocol: CameraProtocol.legacyWifi),
    SupportedCamera(modelCode: 'DSC-RX100M6', displayName: 'RX100 VI', brand: CameraBrand.sony, protocol: CameraProtocol.legacyWifi),
    SupportedCamera(modelCode: 'DSC-RX100M7', displayName: 'RX100 VII', brand: CameraBrand.sony, protocol: CameraProtocol.legacyWifi),
    SupportedCamera(modelCode: 'DSC-RX10', displayName: 'RX10', brand: CameraBrand.sony, protocol: CameraProtocol.legacyWifi),
    SupportedCamera(modelCode: 'DSC-RX10M2', displayName: 'RX10 II', brand: CameraBrand.sony, protocol: CameraProtocol.legacyWifi),
    SupportedCamera(modelCode: 'DSC-RX10M3', displayName: 'RX10 III', brand: CameraBrand.sony, protocol: CameraProtocol.legacyWifi),
    SupportedCamera(modelCode: 'DSC-RX10M4', displayName: 'RX10 IV', brand: CameraBrand.sony, protocol: CameraProtocol.legacyWifi),
    SupportedCamera(modelCode: 'DSC-RX1', displayName: 'RX1', brand: CameraBrand.sony, protocol: CameraProtocol.legacyWifi),
    SupportedCamera(modelCode: 'DSC-RX1R', displayName: 'RX1R', brand: CameraBrand.sony, protocol: CameraProtocol.legacyWifi),
    SupportedCamera(modelCode: 'DSC-ZV1', displayName: 'ZV-1', brand: CameraBrand.sony, protocol: CameraProtocol.legacyWifi),
    SupportedCamera(modelCode: 'ILCE-7C', displayName: 'Alpha 7C', brand: CameraBrand.sony, protocol: CameraProtocol.legacyWifi, manualExposure: false),
    SupportedCamera(modelCode: 'DSC-ZV-E10', displayName: 'ZV-E10', brand: CameraBrand.sony, protocol: CameraProtocol.legacyWifi),
    SupportedCamera(modelCode: 'DSC-QX1', displayName: 'QX1 (lens-style)', brand: CameraBrand.sony, protocol: CameraProtocol.legacyWifi),

    // ── Sony — modern (2021+): native CR SDK via USB ──
    SupportedCamera(modelCode: 'ILCE-1', displayName: 'Alpha 1', brand: CameraBrand.sony, protocol: CameraProtocol.crSdkNative),
    SupportedCamera(modelCode: 'ILCE-9M3', displayName: 'Alpha 9 III', brand: CameraBrand.sony, protocol: CameraProtocol.crSdkNative),
    SupportedCamera(modelCode: 'ILCE-7RM5', displayName: 'Alpha 7R V', brand: CameraBrand.sony, protocol: CameraProtocol.crSdkNative),
    SupportedCamera(modelCode: 'ILCE-7RM4A', displayName: 'Alpha 7R IVa', brand: CameraBrand.sony, protocol: CameraProtocol.crSdkNative),
    SupportedCamera(modelCode: 'ILCE-7RM4', displayName: 'Alpha 7R IV', brand: CameraBrand.sony, protocol: CameraProtocol.crSdkNative),
    SupportedCamera(modelCode: 'ILCE-7M4', displayName: 'Alpha 7 IV', brand: CameraBrand.sony, protocol: CameraProtocol.crSdkNative),
    SupportedCamera(modelCode: 'ILCE-7SM3-N', displayName: 'Alpha 7S III', brand: CameraBrand.sony, protocol: CameraProtocol.crSdkNative),
    SupportedCamera(modelCode: 'ILCE-7CR', displayName: 'Alpha 7CR', brand: CameraBrand.sony, protocol: CameraProtocol.crSdkNative),
    SupportedCamera(modelCode: 'ILCE-7CM2', displayName: 'Alpha 7C II', brand: CameraBrand.sony, protocol: CameraProtocol.crSdkNative),
    SupportedCamera(modelCode: 'ILCE-6700', displayName: 'Alpha 6700', brand: CameraBrand.sony, protocol: CameraProtocol.crSdkNative),
    SupportedCamera(modelCode: 'ILME-FX3', displayName: 'FX3', brand: CameraBrand.sony, protocol: CameraProtocol.crSdkNative),
    SupportedCamera(modelCode: 'ILME-FX30', displayName: 'FX30', brand: CameraBrand.sony, protocol: CameraProtocol.crSdkNative),
    SupportedCamera(modelCode: 'ILME-FX6', displayName: 'FX6', brand: CameraBrand.sony, protocol: CameraProtocol.crSdkNative),
    SupportedCamera(modelCode: 'DSC-ZV-E1', displayName: 'ZV-E1', brand: CameraBrand.sony, protocol: CameraProtocol.crSdkNative),
    SupportedCamera(modelCode: 'DSC-ZV1M2', displayName: 'ZV-1 II', brand: CameraBrand.sony, protocol: CameraProtocol.crSdkNative),
    SupportedCamera(modelCode: 'ILX-LR1', displayName: 'ILX-LR1', brand: CameraBrand.sony, protocol: CameraProtocol.crSdkNative),

    // ── Sony — 1st gen (2013): USB PTP only, no Wi-Fi remote ──
    SupportedCamera(modelCode: 'ILCE-7', displayName: 'Alpha 7', brand: CameraBrand.sony, protocol: CameraProtocol.usbPtp, notes: 'USB only — no Wi-Fi remote on this model'),
    SupportedCamera(modelCode: 'ILCE-7R', displayName: 'Alpha 7R', brand: CameraBrand.sony, protocol: CameraProtocol.usbPtp, notes: 'USB only — no Wi-Fi remote on this model'),
    SupportedCamera(modelCode: 'ILCE-7S', displayName: 'Alpha 7S', brand: CameraBrand.sony, protocol: CameraProtocol.usbPtp, notes: 'USB only — no Wi-Fi remote on this model'),

    // ── Fujifilm — Wi-Fi HTTP API ──
    SupportedCamera(modelCode: 'X-T3', displayName: 'Fujifilm X-T3', brand: CameraBrand.fujifilm, protocol: CameraProtocol.fujifilmWifi),
    SupportedCamera(modelCode: 'X-T4', displayName: 'Fujifilm X-T4', brand: CameraBrand.fujifilm, protocol: CameraProtocol.fujifilmWifi),
    SupportedCamera(modelCode: 'X-T5', displayName: 'Fujifilm X-T5', brand: CameraBrand.fujifilm, protocol: CameraProtocol.fujifilmWifi),
    SupportedCamera(modelCode: 'X-T30', displayName: 'Fujifilm X-T30', brand: CameraBrand.fujifilm, protocol: CameraProtocol.fujifilmWifi),
    SupportedCamera(modelCode: 'X-T30II', displayName: 'Fujifilm X-T30 II', brand: CameraBrand.fujifilm, protocol: CameraProtocol.fujifilmWifi),
    SupportedCamera(modelCode: 'X-S10', displayName: 'Fujifilm X-S10', brand: CameraBrand.fujifilm, protocol: CameraProtocol.fujifilmWifi),
    SupportedCamera(modelCode: 'X-S20', displayName: 'Fujifilm X-S20', brand: CameraBrand.fujifilm, protocol: CameraProtocol.fujifilmWifi),
    SupportedCamera(modelCode: 'X-E4', displayName: 'Fujifilm X-E4', brand: CameraBrand.fujifilm, protocol: CameraProtocol.fujifilmWifi),
    SupportedCamera(modelCode: 'X-H2', displayName: 'Fujifilm X-H2', brand: CameraBrand.fujifilm, protocol: CameraProtocol.fujifilmWifi),
    SupportedCamera(modelCode: 'X-H2S', displayName: 'Fujifilm X-H2S', brand: CameraBrand.fujifilm, protocol: CameraProtocol.fujifilmWifi),
    SupportedCamera(modelCode: 'X100V', displayName: 'Fujifilm X100V', brand: CameraBrand.fujifilm, protocol: CameraProtocol.fujifilmWifi),
    SupportedCamera(modelCode: 'X100VI', displayName: 'Fujifilm X100VI', brand: CameraBrand.fujifilm, protocol: CameraProtocol.fujifilmWifi),
    SupportedCamera(modelCode: 'GFX50S', displayName: 'Fujifilm GFX50S', brand: CameraBrand.fujifilm, protocol: CameraProtocol.fujifilmWifi),
    SupportedCamera(modelCode: 'GFX50SII', displayName: 'Fujifilm GFX50S II', brand: CameraBrand.fujifilm, protocol: CameraProtocol.fujifilmWifi),
    SupportedCamera(modelCode: 'GFX100', displayName: 'Fujifilm GFX100', brand: CameraBrand.fujifilm, protocol: CameraProtocol.fujifilmWifi),
    SupportedCamera(modelCode: 'GFX100S', displayName: 'Fujifilm GFX100S', brand: CameraBrand.fujifilm, protocol: CameraProtocol.fujifilmWifi),
    SupportedCamera(modelCode: 'GFX100SII', displayName: 'Fujifilm GFX100S II', brand: CameraBrand.fujifilm, protocol: CameraProtocol.fujifilmWifi),

    // ── Canon — USB PTP (no open Wi-Fi protocol) ──
    SupportedCamera(modelCode: 'EOS-4000D', displayName: 'Canon EOS 4000D', brand: CameraBrand.canon, protocol: CameraProtocol.usbPtp, notes: 'USB only — no Wi-Fi on this model'),
    SupportedCamera(modelCode: 'EOS-2000D', displayName: 'Canon EOS 2000D', brand: CameraBrand.canon, protocol: CameraProtocol.usbPtp, notes: 'USB only — no Wi-Fi on this model'),
    SupportedCamera(modelCode: 'EOS-250D', displayName: 'Canon EOS 250D / Rebel SL3', brand: CameraBrand.canon, protocol: CameraProtocol.usbPtp, notes: 'USB recommended'),
    SupportedCamera(modelCode: 'EOS-800D', displayName: 'Canon EOS 800D / T7i', brand: CameraBrand.canon, protocol: CameraProtocol.usbPtp, notes: 'USB recommended'),
    SupportedCamera(modelCode: 'EOS-M50', displayName: 'Canon EOS M50', brand: CameraBrand.canon, protocol: CameraProtocol.usbPtp, notes: 'USB recommended'),
    SupportedCamera(modelCode: 'EOS-R', displayName: 'Canon EOS R', brand: CameraBrand.canon, protocol: CameraProtocol.usbPtp, notes: 'USB recommended'),
    SupportedCamera(modelCode: 'EOS-RP', displayName: 'Canon EOS RP', brand: CameraBrand.canon, protocol: CameraProtocol.usbPtp, notes: 'USB recommended'),
    SupportedCamera(modelCode: 'EOS-R6', displayName: 'Canon EOS R6', brand: CameraBrand.canon, protocol: CameraProtocol.usbPtp, notes: 'USB recommended'),
    SupportedCamera(modelCode: 'EOS-R6M2', displayName: 'Canon EOS R6 Mark II', brand: CameraBrand.canon, protocol: CameraProtocol.usbPtp, notes: 'USB recommended'),
    SupportedCamera(modelCode: 'EOS-R5', displayName: 'Canon EOS R5', brand: CameraBrand.canon, protocol: CameraProtocol.usbPtp, notes: 'USB recommended'),
    SupportedCamera(modelCode: 'EOS-R50', displayName: 'Canon EOS R50', brand: CameraBrand.canon, protocol: CameraProtocol.usbPtp, notes: 'USB recommended'),
    SupportedCamera(modelCode: 'EOS-R10', displayName: 'Canon EOS R10', brand: CameraBrand.canon, protocol: CameraProtocol.usbPtp, notes: 'USB recommended'),

    // ── Nikon — USB PTP / Nikon SDK ──
    SupportedCamera(modelCode: 'D3500', displayName: 'Nikon D3500', brand: CameraBrand.nikon, protocol: CameraProtocol.usbPtp, notes: 'USB (PTP)'),
    SupportedCamera(modelCode: 'D5600', displayName: 'Nikon D5600', brand: CameraBrand.nikon, protocol: CameraProtocol.usbPtp, notes: 'USB (PTP)'),
    SupportedCamera(modelCode: 'D7500', displayName: 'Nikon D7500', brand: CameraBrand.nikon, protocol: CameraProtocol.usbPtp, notes: 'USB (PTP)'),
    SupportedCamera(modelCode: 'Z5', displayName: 'Nikon Z5', brand: CameraBrand.nikon, protocol: CameraProtocol.usbPtp, notes: 'USB (PTP)'),
    SupportedCamera(modelCode: 'Z6', displayName: 'Nikon Z6', brand: CameraBrand.nikon, protocol: CameraProtocol.usbPtp, notes: 'USB (PTP)'),
    SupportedCamera(modelCode: 'Z6II', displayName: 'Nikon Z6 II', brand: CameraBrand.nikon, protocol: CameraProtocol.usbPtp, notes: 'USB (PTP)'),
    SupportedCamera(modelCode: 'Z6III', displayName: 'Nikon Z6 III', brand: CameraBrand.nikon, protocol: CameraProtocol.usbPtp, notes: 'USB (PTP)'),
    SupportedCamera(modelCode: 'Z7II', displayName: 'Nikon Z7 II', brand: CameraBrand.nikon, protocol: CameraProtocol.usbPtp, notes: 'USB (PTP)'),
    SupportedCamera(modelCode: 'Z8', displayName: 'Nikon Z8', brand: CameraBrand.nikon, protocol: CameraProtocol.usbPtp, notes: 'USB (PTP)'),
    SupportedCamera(modelCode: 'Z9', displayName: 'Nikon Z9', brand: CameraBrand.nikon, protocol: CameraProtocol.usbPtp, notes: 'USB (PTP)'),
    SupportedCamera(modelCode: 'Z50', displayName: 'Nikon Z50', brand: CameraBrand.nikon, protocol: CameraProtocol.usbPtp, notes: 'USB (PTP)'),
    SupportedCamera(modelCode: 'Zfc', displayName: 'Nikon Zfc', brand: CameraBrand.nikon, protocol: CameraProtocol.usbPtp, notes: 'USB (PTP)'),

    // ── Panasonic — Wi-Fi HTTP API on recent Lumix ──
    SupportedCamera(modelCode: 'DC-S1', displayName: 'Lumix S1', brand: CameraBrand.panasonic, protocol: CameraProtocol.panasonicWifi),
    SupportedCamera(modelCode: 'DC-S5', displayName: 'Lumix S5', brand: CameraBrand.panasonic, protocol: CameraProtocol.panasonicWifi),
    SupportedCamera(modelCode: 'DC-S5M2', displayName: 'Lumix S5 II', brand: CameraBrand.panasonic, protocol: CameraProtocol.panasonicWifi),
    SupportedCamera(modelCode: 'DC-S9', displayName: 'Lumix S9', brand: CameraBrand.panasonic, protocol: CameraProtocol.panasonicWifi),
    SupportedCamera(modelCode: 'DC-G9', displayName: 'Lumix G9', brand: CameraBrand.panasonic, protocol: CameraProtocol.panasonicWifi),
    SupportedCamera(modelCode: 'DC-G9M2', displayName: 'Lumix G9 II', brand: CameraBrand.panasonic, protocol: CameraProtocol.panasonicWifi),
    SupportedCamera(modelCode: 'DC-G100', displayName: 'Lumix G100', brand: CameraBrand.panasonic, protocol: CameraProtocol.panasonicWifi),
    SupportedCamera(modelCode: 'DC-GH6', displayName: 'Lumix GH6', brand: CameraBrand.panasonic, protocol: CameraProtocol.panasonicWifi),
    SupportedCamera(modelCode: 'DC-GH7', displayName: 'Lumix GH7', brand: CameraBrand.panasonic, protocol: CameraProtocol.panasonicWifi),

    // ── OM System / Olympus — Wi-Fi HTTP API ──
    SupportedCamera(modelCode: 'OM-1', displayName: 'OM System OM-1', brand: CameraBrand.omSystem, protocol: CameraProtocol.omSystemWifi),
    SupportedCamera(modelCode: 'OM-5', displayName: 'OM System OM-5', brand: CameraBrand.omSystem, protocol: CameraProtocol.omSystemWifi),
    SupportedCamera(modelCode: 'E-M1X', displayName: 'Olympus OM-D E-M1X', brand: CameraBrand.omSystem, protocol: CameraProtocol.omSystemWifi),
    SupportedCamera(modelCode: 'E-M1M3', displayName: 'OM System OM-1 Mark II', brand: CameraBrand.omSystem, protocol: CameraProtocol.omSystemWifi),
    SupportedCamera(modelCode: 'E-M10M4', displayName: 'Olympus OM-D E-M10 Mark IV', brand: CameraBrand.omSystem, protocol: CameraProtocol.omSystemWifi),
  ];

  static List<SupportedCamera> byBrand(CameraBrand brand) =>
      all.where((c) => c.brand == brand).toList();

  static List<SupportedCamera> byProtocol(CameraProtocol protocol) =>
      all.where((c) => c.protocol == protocol).toList();

  static SupportedCamera? findByModelCode(String code) {
    for (final c in all) {
      if (c.modelCode == code) return c;
    }
    return null;
  }
}
