import 'dart:typed_data';

import 'package:azmoon_saz/features/exam_creation/data/pdf_opener_stub.dart'
    if (dart.library.html) 'pdf_opener_web.dart'
    if (dart.library.io) 'pdf_opener_io.dart';

Future<bool> openPdfBytes(Uint8List bytes, {required String fileName}) =>
    openPdf(bytes, fileName: fileName);
