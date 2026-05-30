import 'package:firebase_storage/firebase_storage.dart';

Future<TaskSnapshot> uploadProfileImageFile({
  required Reference ref,
  required String path,
  required SettableMetadata metadata,
}) {
  throw UnsupportedError('File upload is not supported on this platform.');
}
