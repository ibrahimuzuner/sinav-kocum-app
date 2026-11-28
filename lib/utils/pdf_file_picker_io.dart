import 'dart:typed_data';
import 'package:file_picker/file_picker.dart';

class PickedPdfFile {
  final String name;
  final Uint8List bytes;
  const PickedPdfFile({required this.name, required this.bytes});
}

Future<PickedPdfFile?> pickPdfFilePlatform() async {
  try {
    final result = await FilePicker.pickFiles(
      type: FileType.custom,
      allowedExtensions: ['pdf'],
      withData: true,
    );
    if (result == null || result.files.isEmpty) return null;
    final file = result.files.first;
    if (file.bytes == null || file.bytes!.isEmpty) return null;
    return PickedPdfFile(name: file.name, bytes: file.bytes!);
  } catch (e) {
    rethrow;
  }
}
