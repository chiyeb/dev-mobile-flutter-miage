import 'dart:js_interop';
import 'dart:js_interop_unsafe';

@JS('classifyActivityImage')
external JSPromise<JSArray<JSString>>? _jsClassifyActivityImage(
  JSString dataUrl,
);

Future<List<String>> classifyDataUrlWithPlatformModel(String dataUrl) async {
  if (!globalContext.has('classifyActivityImage')) {
    return const <String>[];
  }

  final promise = _jsClassifyActivityImage(dataUrl.toJS);
  if (promise == null) {
    return const <String>[];
  }

  final jsLabels = await promise.toDart;
  return jsLabels.toDart
      .map((label) => label.toDart.trim())
      .where((label) => label.isNotEmpty)
      .toList();
}
