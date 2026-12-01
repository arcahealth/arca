import 'package:file_picker/file_picker.dart';
import 'package:image_picker/image_picker.dart';

/// Contract for picking images or PDF documents from the host platform.
abstract interface class DocumentPickerService {
  /// Picks an image file from the device photo library and returns its path.
  Future<String?> pickImageFromGallery();

  /// Captures a photo using the device camera and returns its file path.
  Future<String?> captureImageFromCamera();

  /// Picks a PDF document from the device file system and returns its path.
  Future<String?> pickPdfFile();
}

/// Platform-backed [DocumentPickerService] using `image_picker` and `file_picker`.
final class NativeDocumentPickerService implements DocumentPickerService {
  NativeDocumentPickerService({
    ImagePicker? imagePicker,
    Future<PlatformFile?> Function()? pickPdf,
  }) : _imagePicker = imagePicker ?? ImagePicker(),
       _pickPdf = pickPdf ?? _defaultPickPdf;

  final ImagePicker _imagePicker;
  final Future<PlatformFile?> Function() _pickPdf;

  static Future<PlatformFile?> _defaultPickPdf() => FilePicker.pickFile(
    type: .custom,
    allowedExtensions: const ['pdf'],
  );

  @override
  Future<String?> pickImageFromGallery() async {
    final file = await _imagePicker.pickImage(source: .gallery);
    return file?.path;
  }

  @override
  Future<String?> captureImageFromCamera() async {
    final file = await _imagePicker.pickImage(source: .camera);
    return file?.path;
  }

  @override
  Future<String?> pickPdfFile() async {
    final file = await _pickPdf();
    return file?.path;
  }
}
