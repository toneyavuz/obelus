import 'package:collection/collection.dart';
import 'package:path/path.dart' as p;

typedef NamedPart = ({String path, bool isFile});

NamedPart? partNamed(String name, Iterable<String> paths, {String near = ''}) {
  final wanted = p.posix.normalize(name);
  bool isMeant(String path) => path == wanted || path.endsWith('/$wanted');
  final found = <NamedPart>{
    for (final path in paths) ...{
      if (isMeant(path) || isMeant(p.posix.withoutExtension(path))) (path: path, isFile: true),
      for (final folder in _foldersOf(path))
        if (isMeant(folder)) (path: folder, isFile: false),
    },
  };
  final nearest = minBy(found, (part) => _distance(part.path, near), compare: _compareDistances);
  if (nearest == null) return null;
  final distance = _distance(nearest.path, near);
  return found.where((part) => _distance(part.path, near) == distance).singleOrNull;
}

Iterable<String> _foldersOf(String path) sync* {
  for (var end = path.lastIndexOf('/'); end != -1; end = path.lastIndexOf('/', end - 1)) {
    yield path.substring(0, end);
  }
}

typedef _Distance = ({int shared, int depth});

_Distance _distance(String path, String near) {
  final steps = path.split('/');
  final shared = IterableZip([steps, near.split('/')]).takeWhile((pair) => pair[0] == pair[1]);
  return (shared: shared.length, depth: steps.length);
}

int _compareDistances(_Distance a, _Distance b) =>
    a.shared == b.shared ? a.depth.compareTo(b.depth) : b.shared.compareTo(a.shared);
