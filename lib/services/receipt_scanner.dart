import 'dart:io';

import 'package:google_mlkit_text_recognition/google_mlkit_text_recognition.dart';
import 'package:path/path.dart' as p;
import 'package:path_provider/path_provider.dart';

class ReceiptScanResult {
  const ReceiptScanResult({required this.text, required this.cachedImagePath});
  final String text;
  final String cachedImagePath;
}

class ReceiptScanner {
  Future<ReceiptScanResult> recognize(String sourcePath) async {
    final recognizer = TextRecognizer(script: TextRecognitionScript.latin);
    try {
      final input = InputImage.fromFilePath(sourcePath);
      final recognized = await recognizer.processImage(input);
      final directory = await getApplicationDocumentsDirectory();
      final receipts = Directory(p.join(directory.path, 'receipts'));
      await receipts.create(recursive: true);
      final extension = p.extension(sourcePath).isEmpty ? '.jpg' : p.extension(sourcePath);
      final target = p.join(
        receipts.path,
        'receipt_${DateTime.now().millisecondsSinceEpoch}$extension',
      );
      await File(sourcePath).copy(target);
      return ReceiptScanResult(text: recognized.text, cachedImagePath: target);
    } finally {
      await recognizer.close();
    }
  }
}

