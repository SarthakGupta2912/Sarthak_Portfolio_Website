import 'dart:js_interop';

import 'quality.dart';

@JS('navigator.hardwareConcurrency')
external num? get _hardwareConcurrency;

@JS('navigator.deviceMemory')
external num? get _deviceMemory;

@JS('navigator.userAgent')
external String get _userAgent;

@JS('window.__sgWebgl2')
external bool? get _webgl2;

DeviceHints probeDevice() {
  try {
    final cores = _hardwareConcurrency?.toInt() ?? 8;
    final memory = _deviceMemory?.toDouble() ?? 8;
    final mobile = RegExp(
      r'Android|iPhone|iPad|iPod|Mobile|Silk',
      caseSensitive: false,
    ).hasMatch(_userAgent);
    return DeviceHints(
      cores: cores,
      memory: memory,
      mobile: mobile,
      webgl2: _webgl2 ?? true,
    );
  } catch (_) {
    return const DeviceHints();
  }
}
