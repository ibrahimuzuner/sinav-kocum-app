import 'pdf_file_picker_stub.dart'
    if (dart.library.js_interop) 'pdf_file_picker_web.dart'
    if (dart.library.io) 'pdf_file_picker_io.dart';

export 'pdf_file_picker_stub.dart' show PickedPdfFile;

class PdfFilePickerHelper {
  /// Platforma göre (Web veya Mobil) en uygun ve güvenilir dosya seçiciyi çalıştırır
  static Future<PickedPdfFile?> pickPdf() => pickPdfFilePlatform();
}
