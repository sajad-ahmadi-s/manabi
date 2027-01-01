import 'dart:typed_data';

import 'package:manabi/features/results/data/export_opener_stub.dart'
    if (dart.library.js_interop) 'export_opener_web.dart'
    if (dart.library.io) 'export_opener_io.dart';

Future<bool> openCsvBytes(Uint8List bytes, {required String fileName}) =>
    openCsv(bytes, fileName: fileName);
