final class StoredFile {
  const StoredFile({
    required this.id,
    required this.ownerId,
    required this.name,
    required this.mimeType,
    required this.sizeBytes,
  });

  final String id;
  final String ownerId;
  final String name;
  final String mimeType;
  final int sizeBytes;
}
