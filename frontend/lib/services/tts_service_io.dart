import 'package:flutter/services.dart';

const MethodChannel _ttsChannel = MethodChannel('com.agriai/tts');

Future<bool> platformSpeak(String text, String localeTag) async {
  try {
    final ok = await _ttsChannel.invokeMethod<bool>('speak', {
      'text': text,
      'locale': localeTag,
    });
    return ok ?? false;
  } on MissingPluginException {
    return false;
  } catch (_) {
    return false;
  }
}

Future<void> platformStop() async {
  try {
    await _ttsChannel.invokeMethod<void>('stop');
  } on MissingPluginException {
    // Ignore on unsupported desktop/test targets.
  } catch (_) {}
}
