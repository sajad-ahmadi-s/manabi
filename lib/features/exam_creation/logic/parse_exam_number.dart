int? parseExamNumber(String value) {
  final normalized = value
      .trim()
      .replaceAllMapped(RegExp('[۰-۹]'), (match) {
        return String.fromCharCode(match.group(0)!.codeUnitAt(0) - 1728);
      })
      .replaceAllMapped(RegExp('[٠-٩]'), (match) {
        return String.fromCharCode(match.group(0)!.codeUnitAt(0) - 1584);
      });
  return int.tryParse(normalized);
}
