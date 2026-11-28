import 'dart:typed_data';

class PickedPdfFile {
  final String name;
  final Uint8List bytes;
  const PickedPdfFile({required this.name, required this.bytes});
}

Future<PickedPdfFile?> pickPdfFilePlatform() async {
  return null;
}
