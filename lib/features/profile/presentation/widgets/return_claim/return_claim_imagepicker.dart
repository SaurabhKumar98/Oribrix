import 'dart:io';

import 'package:image_picker/image_picker.dart';

class ReturnClaimImagePicker {
  final ImagePicker _picker = ImagePicker();

  Future<File?> pickImage() async {
    final XFile? image = await _picker.pickImage(
      source: ImageSource.gallery,
      imageQuality: 80,
      maxWidth: 1600,
    );

    if (image == null) {
      return null;
    }

    return File(image.path);
  }
}
