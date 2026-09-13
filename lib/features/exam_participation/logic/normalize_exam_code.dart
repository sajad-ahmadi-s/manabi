String? normalizeExamCode(String value) {
  final code = value.trim();
  return code.isEmpty ? null : code;
}
