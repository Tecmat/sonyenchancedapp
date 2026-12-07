import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../providers/camera_provider.dart';
import '../services/sony_camera_api.dart';
import 'liveview_screen.dart';

class ConnectScreen extends StatefulWidget {
  const ConnectScreen({super.key});

  @override
  State<ConnectScreen> createState() => _ConnectScreenState();
}

class _ConnectScreenState extends State<ConnectScreen> {
  final _hostController = TextEditingController(
    text: SonyCameraApi.defaultCameraIp,
  );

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
              const SizedBox(height: 48),
              const Icon(Icons.photo_camera, size: 72, color: Colors.orange),
              const SizedBox(height: 16),
              Text(
                'Sony Enhanced App',
                textAlign: TextAlign.center,
                style: Theme.of(context).textTheme.headlineMedium?.copyWith(
                      fontWeight: FontWeight.bold,
                    ),
              ),
              const SizedBox(height: 8),
              Text(
                'Remote control for Sony Alpha A7 III',
                textAlign: TextAlign.center,
                style: Theme.of(context).textTheme.bodyMedium?.copyWith(
                      color: Colors.white54,
                    ),
              ),
              const SizedBox(height: 48),
              TextField(
                controller: _hostController,
                decoration: const InputDecoration(
                  labelText: 'Camera IP',
                  hintText: '192.168.122.1',
                  prefixIcon: Icon(Icons.wifi),
                  border: OutlineInputBorder(),
                ),
                keyboardType: TextInputType.url,
              ),
              const SizedBox(height: 8),
              Text(
                'Connect your device to the camera Wi-Fi network (DIRECT-xxxx) before connecting.',
                style: Theme.of(context).textTheme.bodySmall?.copyWith(
                      color: Colors.white38,
                    ),
              ),
              const SizedBox(height: 24),
              ElevatedButton.icon(
                onPressed: busy
                    ? null
                    : () async {
                        final ok = await context
                            .read<CameraProvider>()
                            .connect(host: _hostController.text.trim());
                        if (ok && context.mounted) {
                          Navigator.of(context).pushReplacement(
                            MaterialPageRoute(
                              builder: (_) => const LiveViewScreen(),
                            ),
                          );
                        }
                      },
                icon: busy
                    ? const SizedBox(
                        width: 18,
                        height: 18,
                        child: CircularProgressIndicator(strokeWidth: 2),
                      )
                    : const Icon(Icons.link),
                label: Text(busy ? 'Connecting...' : 'Connect to Camera'),
                style: ElevatedButton.styleFrom(
                  padding: const EdgeInsets.symmetric(vertical: 16),
                ),
              ),
              if (provider.status == ConnectionStatus.error) ...[
                const SizedBox(height: 16),
                Text(
                  provider.errorMessage ?? 'Unknown error',
                  textAlign: TextAlign.center,
                  style: const TextStyle(color: Colors.redAccent),
                ),
              ],
              const Spacer(),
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
