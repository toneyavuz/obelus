import 'natural-order.dart';

const _folderOrder = [
  ['common', 'core', 'libs', 'packages', 'shared'],
  [
    'api',
    'app',
    'apps',
    'cmd',
    'crates',
    'internal',
    'lib',
    'pkg',
    'server',
    'services',
    'sources',
    'src',
    'web',
  ],
  <String>[],
  ['database', 'db', 'migrations'],
  ['bin', 'script', 'scripts', 'tool', 'tools'],
  ['e2e', 'integration_test', 'spec', 'test', 'tests'],
  ['deploy', 'docker', 'infra', 'packaging', 'railway'],
  ['doc', 'docs', 'example', 'examples'],
];

final _unknownFolderRank = _folderOrder.indexWhere((names) => names.isEmpty);
final _hiddenFolderRank = _folderOrder.length;
final _rootRank = _folderOrder.length + 1;

const _groupingFolders = {'apps', 'crates', 'db', 'libs', 'packages', 'services'};

const rootArea = '';

String areaOf(String path) {
  final parts = path.split('/');
  if (parts.length == 1) return rootArea;
  return _groupingFolders.contains(parts[0]) && parts.length > 2
      ? '${parts[0]}/${parts[1]}'
      : parts[0];
}

final _testNames = [
  RegExp(r'\.(?:\w+-)?(?:spec|test)(\.[cm]?[jt]sx?)$'),
  RegExp(r'_test(\.(?:dart|go|py|rs))$'),
  RegExp(r'^test_(.+\.py)$'),
  RegExp(r'_spec(\.rb)$'),
  RegExp(r'Tests?(\.(?:cs|java|kt|swift))$'),
];

const _orphanTestRole = 9;
const _otherRole = 5;

final _rolePatterns = [
  (0, RegExp(r'^(AGENTS|CLAUDE|README)\.md$', caseSensitive: false)),
  (1, RegExp(r'^(__main__|main)\.\w+$')),
  (2, RegExp(r'\.module\.\w+$')),
  (3, RegExp(r'\.controller\.\w+$')),
  (4, RegExp(r'\.service\.\w+$')),
];

typedef _FileRank = ({int role, String subject, bool isTest});

int _roleOf(String name) {
  for (final (role, pattern) in _rolePatterns) {
    if (pattern.hasMatch(name)) return role;
  }
  return _otherRole;
}

bool isTestName(String path) => _testedFileOf(path.split('/').last) != null;

String? _testedFileOf(String name) {
  for (final pattern in _testNames) {
    if (pattern.hasMatch(name)) {
      return name.replaceFirstMapped(pattern, (match) => match.group(1)!);
    }
  }
  return null;
}

_FileRank _rankOf(String folder, String name, Set<String> known) {
  final subject = _testedFileOf(name);
  if (subject == null) return (role: _roleOf(name), subject: name, isTest: false);
  final isPaired = known.contains(folder + subject);
  return (role: isPaired ? _roleOf(subject) : _orphanTestRole, subject: subject, isTest: true);
}

int _firstDifference(List<int Function()> comparisons) {
  for (final compare in comparisons) {
    final result = compare();
    if (result != 0) return result;
  }
  return 0;
}

int _compareFiles(String folder, String left, String right, Set<String> known) {
  final a = _rankOf(folder, left, known);
  final b = _rankOf(folder, right, known);
  return _firstDifference([
    () => a.role.compareTo(b.role),
    () => compareNaturally(a.subject, b.subject),
    () => (a.isTest ? 1 : 0) - (b.isTest ? 1 : 0),
    () => compareNaturally(left, right),
  ]);
}

int _folderRank(String path) {
  final area = areaOf(path);
  if (area == rootArea) return _rootRank;
  if (area.startsWith('.')) return _hiddenFolderRank;
  final first = area.toLowerCase().split('/').first;
  final rank = _folderOrder.indexWhere((names) => names.contains(first));
  return rank == -1 ? _unknownFolderRank : rank;
}

int _comparePaths(String left, String right, Set<String> known) {
  final byArea = _firstDifference([
    () => _folderRank(left).compareTo(_folderRank(right)),
    () => compareNaturally(areaOf(left), areaOf(right)),
  ]);
  if (byArea != 0) return byArea;

  final leftParts = left.split('/');
  final rightParts = right.split('/');
  var depth = 0;
  while (depth < leftParts.length &&
      depth < rightParts.length &&
      leftParts[depth] == rightParts[depth]) {
    depth++;
  }
  if (depth == leftParts.length || depth == rightParts.length) return 0;

  final isLeftFile = depth == leftParts.length - 1;
  final isRightFile = depth == rightParts.length - 1;
  if (isLeftFile != isRightFile) return isLeftFile ? -1 : 1;
  if (!isLeftFile) return compareNaturally(leftParts[depth], rightParts[depth]);
  final folder = leftParts.take(depth).map((part) => '$part/').join();
  return _compareFiles(folder, leftParts[depth], rightParts[depth], known);
}

List<String> sortForReading(Iterable<String> paths) {
  final known = paths.toSet();
  return known.toList()..sort((left, right) => _comparePaths(left, right, known));
}
