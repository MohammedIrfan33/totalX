import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:image_picker/image_picker.dart';
import 'package:totalx/core/errors/app_exception.dart';
import 'package:totalx/core/services/image_picker_service.dart';

void main() {
  group('ImagePickerService', () {
    test('returns FileImage when image is picked', () async {
      final service = ImagePickerService(
        pickImage: (source) async {
          expect(source, ImageSource.camera);
          return XFile('/tmp/test_photo.jpg');
        },
      );

      final image = await service.pickPhoto(ImageSource.camera);
      expect(image, isA<FileImage>());
    });

    test('returns null when user cancels', () async {
      final service = ImagePickerService(pickImage: (_) async => null);
      expect(await service.pickPhoto(ImageSource.gallery), isNull);
    });

    test('throws ValidationException on PlatformException', () async {
      final service = ImagePickerService(
        pickImage: (_) async => throw PlatformException(
          code: 'camera_access_denied',
          message: 'Camera permission denied',
        ),
      );

      expect(
        () => service.pickPhoto(ImageSource.camera),
        throwsA(isA<ValidationException>()),
      );
    });
  });
}
