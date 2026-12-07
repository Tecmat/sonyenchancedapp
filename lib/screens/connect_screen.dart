import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../models/supported_camera.dart';
import '../providers/camera_provider.dart';
import '../services/camera_transport.dart';
import '../services/legacy_camera_api.dart';
import '../services/fujifilm_camera_api.dart';
import 'liveview_screen.dart';

class ConnectScreen extends StatefulWidget {
  const ConnectScreen({super.key});

  @override
  State<ConnectScreen> createState() => _ConnectScreenState();
}

class _ConnectScreenState extends State<ConnectScreen> {
  final _hostController = TextEditingController(text: LegacyCameraApi.defaultCameraIp);
  CameraProtocol _protocol = CameraProtocol.legacyWifi;

  static String _defaultHost(CameraProtocol p) {
    switch (p) {
      case CameraProtocol.legacyWifi: return LegacyCameraApi.defaultCameraIp;
      case CameraProtocol.fujifilmWifi: return FujifilmCameraApi.defaultCameraIp;
      case CameraProtocol.panasonicWifi: return '192.168.1.1';
      case CameraProtocol.omSystemWifi: return '192.168.1.1';
      case CameraProtocol.crSdkNative:
      case CameraProtocol.usbPtp: return 'usb';
    }
  }

  @override
  void dispose() {
    _hostController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final provider = context.watch<CameraProvider>();
    final busy = provider.status == ConnectionStatus.connecting;

    return Scaffold(
      body: SafeArea(
        child: Padding(
          padding: const EdgeInsets.all(24),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              const SizedBox(height: 32),
              const Icon(Icons.photo_camera, size: 64, color: Colors.orange),
              const SizedBox(height: 12),
              Text(
                'Sony Enhanced App',
                textAlign: TextAlign.center,
                style: Theme.of(context).textTheme.headlineMedium?.copyWith(fontWeight: FontWeight.bold),
              ),
              const SizedBox(height: 6),
              Text(
                'Multi-brand camera remote — v0.1.2',
                textAlign: TextAlign.center,
                style: Theme.of(context).textTheme.bodyMedium?.copyWith(color: Colors.white54),
              ),
              const SizedBox(height: 32),
              DropdownButtonFormField<CameraProtocol>(
                initialValue: _protocol,
                decoration: const InputDecoration(
                  labelText: 'Camera type',
                  prefixIcon: Icon(Icons.devices),
                  border: OutlineInputBorder(),
                ),
                items: const [
                  DropdownMenuItem(value: CameraProtocol.legacyWifi, child: Text('Sony Alpha / Cyber-shot (Wi-Fi)')),
                  DropdownMenuItem(value: CameraProtocol.fujifilmWifi, child: Text('Fujifilm X / GFX (Wi-Fi)')),
                  DropdownMenuItem(value: CameraProtocol.panasonicWifi, child: Text('Panasonic Lumix (Wi-Fi)')),
                  DropdownMenuItem(value: CameraProtocol.omSystemWifi, child: Text('OM System / Olympus (Wi-Fi)')),
                  DropdownMenuItem(value: CameraProtocol.usbPtp, child: Text('Canon / Nikon / Sony 1st gen (USB)')),
                ],
                onChanged: (v) {
                  if (v == null) return;
                  setState(() {
                    _protocol = v;
                    _hostController.text = _defaultHost(v);
                  });
                },
              ),
              const SizedBox(height: 12),
              if (_protocol.isWifi)
                TextField(
                  controller: _hostController,
                  decoration: const InputDecoration(
                    labelText: 'Camera IP',
                    prefixIcon: Icon(Icons.wifi),
                    border: OutlineInputBorder(),
                  ),
                  keyboardType: TextInputType.url,
                )
              else
                Container(
                  padding: const EdgeInsets.all(12),
                  decoration: BoxDecoration(
                    color: Colors.orange.withValues(alpha: 0.1),
                    borderRadius: BorderRadius.circular(8),
                  ),
                  child: const Text(
                    'USB mode requires the native PTP plugin (coming in a future release).',
                    style: TextStyle(color: Colors.orangeAccent, fontSize: 12),
                  ),
                ),
              const SizedBox(height: 8),
              Text(
                'For Wi-Fi: connect your device to the camera network (DIRECT-xxxx / camera AP) first.',
                style: Theme.of(context).textTheme.bodySmall?.copyWith(color: Colors.white38),
              ),
              const SizedBox(height: 20),
              ElevatedButton.icon(
                onPressed: busy
                    ? null
                    : () async {
                        final ok = await context.read<CameraProvider>().connect(
                              protocol: _protocol,
                              host: _protocol.isWifi ? _hostController.text.trim() : null,
                            );
                        if (ok && context.mounted) {
                          Navigator.of(context).pushReplacement(
                            MaterialPageRoute(builder: (_) => const LiveViewScreen()),
                          );
                        }
                      },
                icon: busy
                    ? const SizedBox(
                        width: 18, height: 18,
                        child: CircularProgressIndicator(strokeWidth: 2),
                      )
                    : const Icon(Icons.link),
                label: Text(busy ? 'Connecting...' : 'Connect to Camera'),
                style: ElevatedButton.styleFrom(padding: const EdgeInsets.symmetric(vertical: 16)),
              ),
              if (provider.status == ConnectionStatus.error ||
                  provider.status == ConnectionStatus.usbRequired) ...[
                const SizedBox(height: 16),
                Text(
                  provider.errorMessage ?? 'Unknown error',
                  textAlign: TextAlign.center,
                  style: const TextStyle(color: Colors.redAccent),
                ),
              ],
              const Spacer(),
              _SupportedModelsPreview(protocol: _protocol),
              if (provider.cameraInfo != null)
                Text(
                  '${provider.cameraInfo!.modelName} — API v${provider.cameraInfo!.apiVersion}',
                  textAlign: TextAlign.center,
                  style: Theme.of(context).textTheme.bodySmall,
                ),
            ],
          ),
        ),
      ),
    );
  }
}

class _SupportedModelsPreview extends StatelessWidget {
  final CameraProtocol protocol;
  const _SupportedModelsPreview({required this.protocol});

  @override
  Widget build(BuildContext context) {
    final models = CameraRegistry.all.where((c) => c.protocol == protocol).take(6).toList();
    if (models.isEmpty) return const SizedBox.shrink();
    return Padding(
      padding: const EdgeInsets.only(bottom: 12),
      child: Wrap(
        spacing: 6,
        runSpacing: 6,
        alignment: WrapAlignment.center,
        children: models
            .map((m) => Chip(label: Text(m.displayName, style: const TextStyle(fontSize: 10))))
            .toList(),
      ),
    );
  }
}
