enum FailureCode {
  folderNotFound,
  gitMissing,
  projectNotFound,
  projectGone,
  recordBroken,
  fileNotFound,
  linesOutsideFile,
  tooManyLines,
  noteNotFound,
  noNewCode,
  newCodeNeedsLines,
  codeChanged,
  notUtf8,
  invalidRequest,
  foreignRequest,
  dataFolderHeld,
}

final class ObelusFailure implements Exception {
  const ObelusFailure(this.code);

  final FailureCode code;

  @override
  String toString() => code.name;
}
