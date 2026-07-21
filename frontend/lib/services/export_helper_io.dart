import 'dart:io';
import 'package:path_provider/path_provider.dart';
import 'package:flutter/foundation.dart';

Future<void> downloadFileImpl(String filename, String content) async {
  try {
    final directory = await getApplicationDocumentsDirectory();
    final file = File('${directory.path}/$filename');
    await file.writeAsString(content);
    debugPrint("File successfully exported to: ${file.path}");
  } catch (e) {
    debugPrint("Failed to write local file: $e");
  }
}
