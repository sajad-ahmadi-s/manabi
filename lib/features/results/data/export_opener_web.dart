import 'dart:typed_data';

import 'package:file_picker/file_picker.dart';

Future<bool> openCsv(Uint8List bytes, {required String fileName}) async {
  final mime = switch (fileName.split('.').last) {
    'csv' => 'text/csv',
    'xlsx' =>
      'application/vnd.openxmlformats-officedocument.spreadsheetml.sheet',
    'pdf' => 'application/pdf',
    _ => throw UnsupportedError('Unsupported results format'),
  };
  // Web downloads return no URI. Successful dispatch does not imply a disk write.
  await FilePicker.saveFile(fileName: fileName, bytes: bytes, mimeType: mime);
  return true;
}
