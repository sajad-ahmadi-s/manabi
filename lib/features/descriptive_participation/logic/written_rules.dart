import 'dart:typed_data';

const maxPageBytes = 10 * 1024 * 1024;

enum WrittenIssue { unavailable, invalidImage, tooLarge, limit }

String? answerMediaType(Uint8List bytes) {
  bool starts(List<int> signature, [int offset = 0]) {
    if (bytes.length < signature.length + offset) return false;
    for (var i = 0; i < signature.length; i++) {
      if (bytes[i + offset] != signature[i]) return false;
    }
    return true;
  }

  if (starts([255, 216, 255])) return 'image/jpeg';
  if (starts([137, 80, 78, 71, 13, 10, 26, 10])) return 'image/png';
  if (starts([82, 73, 70, 70]) && starts([87, 69, 66, 80], 8)) {
    return 'image/webp';
  }
  return null;
}

WrittenIssue? checkPage(Iterable<int> sizes, int length) {
  if (length > maxPageBytes) return WrittenIssue.tooLarge;
  if (length <= 0) return WrittenIssue.invalidImage;
  if (sizes.length >= 20 ||
      sizes.fold(length, (sum, n) => sum + n) > 10 * maxPageBytes) {
    return WrittenIssue.limit;
  }
  return null;
}

DateTime? localWrittenDeadline(
  DateTime? deadline,
  DateTime? serverTime,
  DateTime received,
) {
  if (deadline == null || serverTime == null) return deadline;
  return received.add(deadline.difference(serverTime));
}
