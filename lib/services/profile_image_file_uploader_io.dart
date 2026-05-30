import 'dart:io';

import 'package:firebase_storage/firebase_storage.dart';

Future<TaskSnapshot> uploadProfileImageFile({
  required Reference ref,
  required String path,
  required SettableMetadata metadata,
}) async {
  final file = File(path);
  if (!file.existsSync()) {
    throw Exception('Selected image file was not found.');
  }

  return ref.putFile(file, metadata);
}
