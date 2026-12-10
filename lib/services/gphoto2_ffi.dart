import 'dart:ffi';
import 'dart:io';
import 'package:ffi/ffi.dart';

typedef _GpContextNewNative = Pointer<Void> Function();
typedef _GpContextNew = Pointer<Void> Function();

typedef _GpCameraNewNative = Int32 Function(Pointer<Pointer<Void>> camera);
typedef _GpCameraNew = int Function(Pointer<Pointer<Void>> camera);

typedef _GpCameraInitNative = Int32 Function(Pointer<Void> camera, Pointer<Void> context);
typedef _GpCameraInit = int Function(Pointer<Void> camera, Pointer<Void> context);

typedef _GpCameraCaptureNative = Int32 Function(
  Pointer<Void> camera,
  Int32 type,
  Int32 flags,
  Pointer<Void> context,
);
typedef _GpCameraCapture = int Function(Pointer<Void> camera, int type, int flags, Pointer<Void> context);

typedef _GpCameraExitNative = Int32 Function(Pointer<Void> camera, Pointer<Void> context);
typedef _GpCameraExit = int Function(Pointer<Void> camera, Pointer<Void> context);

typedef _GpCameraUnrefNative = Int32 Function(Pointer<Void> camera);
typedef _GpCameraUnref = int Function(Pointer<Void> camera);

typedef _GpContextUnrefNative = Void Function(Pointer<Void> context);
typedef _GpContextUnref = void Function(Pointer<Void> context);

typedef _GpCameraListNewNative = Int32 Function(Pointer<Pointer<Void>> list);
typedef _GpCameraListNew = int Function(Pointer<Pointer<Void>> list);

typedef _GpListCountNative = Int32 Function(Pointer<Void> list);
typedef _GpListCount = int Function(Pointer<Void> list);

typedef _GpListGetNameNative = Int32 Function(Pointer<Void> list, Int32 index, Pointer<Pointer<Utf8>> name);
typedef _GpListGetName = int Function(Pointer<Void> list, int index, Pointer<Pointer<Utf8>> name);

typedef _GpCameraFolderListNative = Int32 Function(
  Pointer<Void> camera,
  Pointer<Utf8> folder,
  Pointer<Void> list,
  Pointer<Void> context,
);
typedef _GpCameraFolderList = int Function(Pointer<Void> camera, Pointer<Utf8> folder, Pointer<Void> list, Pointer<Void> context);

class GPhoto2Exception implements Exception {
  final String message;
  GPhoto2Exception(this.message);
  @override
  String toString() => 'GPhoto2Exception: $message';
}

class GPhoto2 {
  static const int gpCaptureImage = 0;
  static const int gpOk = 0;

  final DynamicLibrary _lib;
  late final _GpContextNew _contextNew;
  late final _GpCameraNew _cameraNew;
  late final _GpCameraInit _cameraInit;
  late final _GpCameraCapture _cameraCapture;
  late final _GpCameraExit _cameraExit;
  late final _GpCameraUnref _cameraUnref;
  late final _GpContextUnref _contextUnref;
  late final _GpCameraListNew _listNew;
  late final _GpListCount _listCount;
  late final _GpListGetName _listGetName;
  late final _GpCameraFolderList _folderList;

  Pointer<Void>? _context;
  Pointer<Void>? _camera;

  GPhoto2._(this._lib) {
    _contextNew = _lib.lookupFunction<_GpContextNewNative, _GpContextNew>('gp_context_new');
    _cameraNew = _lib.lookupFunction<_GpCameraNewNative, _GpCameraNew>('gp_camera_new');
    _cameraInit = _lib.lookupFunction<_GpCameraInitNative, _GpCameraInit>('gp_camera_init');
    _cameraCapture = _lib.lookupFunction<_GpCameraCaptureNative, _GpCameraCapture>('gp_camera_capture');
    _cameraExit = _lib.lookupFunction<_GpCameraExitNative, _GpCameraExit>('gp_camera_exit');
    _cameraUnref = _lib.lookupFunction<_GpCameraUnrefNative, _GpCameraUnref>('gp_camera_unref');
    _contextUnref = _lib.lookupFunction<_GpContextUnrefNative, _GpContextUnref>('gp_context_unref');
    _listNew = _lib.lookupFunction<_GpCameraListNewNative, _GpCameraListNew>('gp_list_new');
    _listCount = _lib.lookupFunction<_GpListCountNative, _GpListCount>('gp_list_count');
    _listGetName = _lib.lookupFunction<_GpListGetNameNative, _GpListGetName>('gp_list_get_name');
    _folderList = _lib.lookupFunction<_GpCameraFolderListNative, _GpCameraFolderList>('gp_camera_folder_list');
  }

  static GPhoto2? tryLoad() {
    if (!Platform.isLinux && !Platform.isMacOS) return null;
    const candidates = [
      'libgphoto2.so.8',
      'libgphoto2.so.6',
      'libgphoto2.so.5',
      'libgphoto2.so',
      'libgphoto2.dylib',
    ];
    for (final name in candidates) {
      try {
        return GPhoto2._(DynamicLibrary.open(name));
      } catch (_) {}
    }
    return null;
  }

  bool get isAvailable => _lib.handle != nullptr;

  void _check(int result, String op) {
    if (result < 0) throw GPhoto2Exception('$op failed (code $result) — check USB connection and camera power');
  }

  Future<void> connect() async {
    _context = _contextNew();
    final camPtr = calloc<Pointer<Void>>();
    _check(_cameraNew(camPtr), 'gp_camera_new');
    _camera = camPtr.value;
    calloc.free(camPtr);
    _check(_cameraInit(_camera!, _context!), 'gp_camera_init');
  }

  Future<bool> ping() async {
    try {
      if (_camera == null) await connect();
      return true;
    } catch (_) {
      return false;
    }
  }

  Future<String> getModelName() async {
    if (_camera == null) await connect();
    return 'USB Camera (PTP)';
  }

  Future<void> takePicture() async {
    if (_camera == null) await connect();
    _check(_cameraCapture(_camera!, gpCaptureImage, 0, _context!), 'capture');
  }

  Future<List<String>> listFiles() async {
    if (_camera == null) await connect();
    final listPtr = calloc<Pointer<Void>>();
    _check(_listNew(listPtr), 'gp_list_new');
    final list = listPtr.value;
    calloc.free(listPtr);
    final folder = '/'.toNativeUtf8();
    _check(_folderList(_camera!, folder, list, _context!), 'folder_list');
    calloc.free(folder);
    final count = _listCount(list);
    final files = <String>[];
    for (var i = 0; i < count; i++) {
      final namePtr = calloc<Pointer<Utf8>>();
      if (_listGetName(list, i, namePtr) == gpOk) {
        files.add(namePtr.value.toDartString());
      }
      calloc.free(namePtr);
    }
    return files;
  }

  void dispose() {
    try {
      if (_camera != null && _context != null) _cameraExit(_camera!, _context!);
      if (_camera != null) _cameraUnref(_camera!);
      if (_context != null) _contextUnref(_context!);
    } catch (_) {}
    _camera = null;
    _context = null;
  }
}
