import 'dart:io';

import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:image_picker/image_picker.dart';
import 'package:totalx/core/constants/app_strings.dart';
import 'package:totalx/core/errors/app_exception.dart';

typedef ImagePickCall = Future<XFile?> Function(ImageSource source);

class ImagePickerService {
  ImagePickerService({
    ImagePickCall? pickImage,
  }) : _pickImage = pickImage ??
            ((source) => ImagePicker().pickImage(
                  source: source,
                  imageQuality: 80,
                  maxWidth: 800,
                ));

  final ImagePickCall _pickImage;

  Future<ImageProvider?> pickPhoto(ImageSource source) async {
    try {
      final file = await _pickImage(source);
      if (file == null) return null;
      return FileImage(File(file.path));
    } on PlatformException catch (e) {
      throw ValidationException(
        e.message?.isNotEmpty == true ? e.message! : AppStrings.imagePickFailed,
        code: e.code,
      );
    } catch (_) {
      throw const StorageException(AppStrings.imagePickFailed);
    }
  }
}
