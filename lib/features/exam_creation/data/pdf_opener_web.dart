import 'dart:typed_data';

import 'package:url_launcher/url_launcher.dart';

Future<bool> openPdf(Uint8List bytes, {required String fileName}) => launchUrl(
  Uri.dataFromBytes(bytes, mimeType: 'application/pdf'),
  mode: LaunchMode.externalApplication,
);
