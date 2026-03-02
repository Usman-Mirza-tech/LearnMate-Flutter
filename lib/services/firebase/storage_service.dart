import 'dart:io';
import 'package:uuid/uuid.dart';

class StorageMethods {
  // Firebase Storage has been removed from the project.
  // Keep the same API so callers don't immediately break; this stub
  // returns an empty string and logs a message.
  Future<String> uploadImageToStorage(String childName, File file) async {
    print('StorageMethods.uploadImageToStorage called, but Firebase Storage has been removed. Skipping upload.');
    return '';
  }
}