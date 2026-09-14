import 'dart:io';
import 'dart:typed_data';

import 'package:open_filex/open_filex.dart';
import 'package:path_provider/path_provider.dart';

Future<bool> openCsv(Uint8List bytes, {required String fileName}) async {
  final directory = await getTemporaryDirectory();
  final file = File('${directory.path}/$fileName');
  await file.writeAsBytes(bytes, flush: true);
  final type = switch (fileName.split('.').last.toLowerCase()) {
    'pdf' => 'application/pdf',
    'xlsx' =>
      'application/vnd.openxmlformats-officedocument.spreadsheetml.sheet',
    _ => 'text/csv',
  };
  final result = await OpenFilex.open(file.path, type: type);
  return result.type == ResultType.done;
}
