enum FileKind {
  text,
  generated,
  data,
  image,
  binary;

  bool get isToRead => this == text;
}

final class FileEntry {
  const FileEntry({
    required this.path,
    required this.kind,
    required this.hash,
    required this.lineCount,
  });

  final String path;
  final FileKind kind;
  final String hash;
  final int lineCount;

  bool hasSameContent(FileEntry other) => hash == other.hash && kind == other.kind;
}

final class FileContent {
  const FileContent({required this.path, required this.hash, required this.text});

  final String path;
  final String hash;
  final String text;
}
