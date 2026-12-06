import 'dart:js_interop';

@JS('speechSynthesis')
external JSObject? get _speechSynthesis;

@JS('SpeechSynthesisUtterance')
extension type _SpeechSynthesisUtterance._(JSObject _) implements JSObject {
  external factory _SpeechSynthesisUtterance(String text);
  external set lang(String value);
}

extension on JSObject {
  external void speak(_SpeechSynthesisUtterance utterance);
  external void cancel();
}

Future<bool> platformSpeak(String text, String localeTag) async {
  final synth = _speechSynthesis;
  if (synth == null) return false;
  synth.cancel();
  final utterance = _SpeechSynthesisUtterance(text);
  utterance.lang = localeTag;
  synth.speak(utterance);
  return true;
}

Future<void> platformStop() async {
  _speechSynthesis?.cancel();
}
