import 'dart:async';
import 'dart:js_interop';
import 'dart:typed_data';
// ignore: depend_on_referenced_packages
import 'package:web/web.dart' as web;

class PickedPdfFile {
  final String name;
  final Uint8List bytes;
  const PickedPdfFile({required this.name, required this.bytes});
}

Future<PickedPdfFile?> pickPdfFilePlatform() {
  final completer = Completer<PickedPdfFile?>();
  final input = web.document.createElement('input') as web.HTMLInputElement;
  input.type = 'file';
  input.accept = '.pdf,application/pdf';
  input.style.display = 'none';

  input.onchange = (web.Event _) {
    final files = input.files;
    if (files == null || files.length == 0) {
      if (!completer.isCompleted) completer.complete(null);
      input.remove();
      return;
    }
    final file = files.item(0)!;
    final fileName = file.name;
    final reader = web.FileReader();

    reader.onload = (web.Event _) {
      try {
        final result = reader.result;
        if (result != null) {
          final jsBuffer = result as JSArrayBuffer;
          final uint8List = jsBuffer.toDart.asUint8List();
          if (!completer.isCompleted) {
            completer.complete(PickedPdfFile(name: fileName, bytes: uint8List));
          }
        } else {
          if (!completer.isCompleted) completer.complete(null);
        }
      } catch (err) {
        if (!completer.isCompleted) completer.completeError(err);
      } finally {
        input.remove();
      }
    }.toJS;

    reader.onerror = (web.Event _) {
      if (!completer.isCompleted) completer.complete(null);
      input.remove();
    }.toJS;

    reader.readAsArrayBuffer(file);
  }.toJS;

  web.document.body?.appendChild(input);
  input.click();
  return completer.future;
}
