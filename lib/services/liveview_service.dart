import 'dart:async';
import 'dart:typed_data';
import 'package:http/http.dart' as http;

class LiveviewFrame {
  final Uint8List jpegBytes;
  final DateTime timestamp;
  LiveviewFrame(this.jpegBytes) : timestamp = DateTime.now();
}

class LiveviewService {
  final String streamUrl;
  http.Client? _client;
  StreamSubscription<List<int>>? _subscription;
  StreamController<LiveviewFrame>? _controller;
  bool _running = false;
  final List<int> _buffer = [];

  static const int jpegSoi = 0xFFD8;
  static const int jpegEoi = 0xFFD9;

  LiveviewService(this.streamUrl);

  bool get isRunning => _running;

  Stream<LiveviewFrame> start() {
    stop();
    _controller = StreamController<LiveviewFrame>.broadcast();
    _client = http.Client();
    _running = true;
    _buffer.clear();

    _client!.send(http.Request('GET', Uri.parse(streamUrl))).then((response) {
      _subscription = response.stream.listen(
        _onData,
        onError: _onError,
        onDone: _onDone,
        cancelOnError: false,
      );
    }).catchError(_onError);

    return _controller!.stream;
  }

  void _onData(List<int> data) {
    if (!_running) return;
    _buffer.addAll(data);
    _extractFrames();
  }

  void _extractFrames() {
    while (true) {
      final start = _findMarker(_buffer, 0, jpegSoi);
      if (start < 0) {
        if (_buffer.length > 4) _buffer.removeRange(0, _buffer.length - 2);
        return;
      }
      final end = _findMarker(_buffer, start + 2, jpegEoi);
      if (end < 0) {
        if (start > 0) _buffer.removeRange(0, start);
        if (_buffer.length > 2 * 1024 * 1024) {
          _buffer.removeRange(0, _buffer.length - 1024);
        }
        return;
      }
      final frameBytes = Uint8List.fromList(_buffer.sublist(start, end + 2));
      _buffer.removeRange(0, end + 2);
      _controller?.add(LiveviewFrame(frameBytes));
    }
  }

  int _findMarker(List<int> data, int from, int marker) {
    if (data.length < from + 2) return -1;
    final hi = (marker >> 8) & 0xFF;
    final lo = marker & 0xFF;
    for (var i = from; i < data.length - 1; i++) {
      if (data[i] == hi && data[i + 1] == lo) return i;
    }
    return -1;
  }

  void _onError(dynamic error) {
    if (_running) _controller?.addError(error);
  }

  void _onDone() {
    if (_running) stop();
  }

  void stop() {
    _running = false;
    _subscription?.cancel();
    _subscription = null;
    _client?.close();
    _client = null;
    _buffer.clear();
    _controller?.close();
    _controller = null;
  }
}
