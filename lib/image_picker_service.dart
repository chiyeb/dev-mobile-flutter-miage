import 'dart:convert';
import 'dart:typed_data';

import 'package:image_picker/image_picker.dart';

const int kMaxEncodedImageDataUriBytes = 700 * 1024;

class PickedImageData {
  const PickedImageData({
    required this.bytes,
    required this.fileName,
    required this.mimeType,
  });

  final Uint8List bytes;
  final String fileName;
  final String mimeType;
}

abstract class ImagePickerService {
  Future<PickedImageData?> pickImage();
}

String inferImageMimeType(String fileName, {String? explicitMimeType}) {
  if (explicitMimeType != null) {
    final normalized = explicitMimeType.trim().toLowerCase();
    if (normalized == 'image/png' ||
        normalized == 'image/webp' ||
        normalized == 'image/jpeg') {
      return normalized;
    }
  }

  final lower = fileName.trim().toLowerCase();
  if (lower.endsWith('.png')) {
    return 'image/png';
  }
  if (lower.endsWith('.webp')) {
    return 'image/webp';
  }
  return 'image/jpeg';
}

String encodeImageToDataUri(
  Uint8List bytes, {
  String mimeType = 'image/jpeg',
}) {
  if (bytes.isEmpty) {
    throw const FormatException("L'image sélectionnée est vide.");
  }

  final encoded = base64Encode(bytes);
  final dataUri = 'data:$mimeType;base64,$encoded';
  if (dataUri.length > kMaxEncodedImageDataUriBytes) {
    throw const FormatException(
      "L'image sélectionnée est trop volumineuse (max 700 Ko).",
    );
  }
  return dataUri;
}

class DefaultImagePickerService implements ImagePickerService {
  DefaultImagePickerService({this.picker});

  final ImagePicker? picker;

  @override
  Future<PickedImageData?> pickImage() async {
    final activePicker = picker ?? ImagePicker();
    final pickedFile = await activePicker.pickImage(
      source: ImageSource.gallery,
      maxWidth: 640,
      maxHeight: 640,
      imageQuality: 70,
    );
    if (pickedFile == null) {
      return null;
    }

    final bytes = await pickedFile.readAsBytes();
    final fileName = pickedFile.name;
    final mimeType = inferImageMimeType(
      fileName,
      explicitMimeType: pickedFile.mimeType,
    );

    return PickedImageData(
      bytes: bytes,
      fileName: fileName,
      mimeType: mimeType,
    );
  }
}
