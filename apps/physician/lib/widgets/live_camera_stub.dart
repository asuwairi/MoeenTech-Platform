import 'dart:typed_data';
import 'package:flutter/material.dart';
import 'package:image_picker/image_picker.dart';

Future<Uint8List?> captureWithCamera(BuildContext context) async {
  final file = await ImagePicker().pickImage(
    source: ImageSource.camera,
    imageQuality: 85,
  );
  return file?.readAsBytes();
}
