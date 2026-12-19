import 'dart:js_interop';

@JS('docucheckRecognizeText')
external JSPromise<JSString> _docucheckRecognizeText(JSString dataUrl, JSString lang);

Future<String> recognizeTextFromBase64(String base64Image, String lang) async {
  final dataUrl = 'data:image/png;base64,$base64Image';
  final jsResult = await _docucheckRecognizeText(dataUrl.toJS, lang.toJS).toDart;
  return jsResult.toDart;
}
