import 'package:flutter_test/flutter_test.dart';
import 'package:obelus/map/board.dart';
import 'package:obelus_core/obelus_core.dart';

List<FileEntry> filesIn(Map<String, int> counts) => [
  for (final MapEntry(key: folder, value: count) in counts.entries)
    for (var index = 0; index < count; index++) file('$folder/$index.ts'),
];

FileEntry file(String path, [int lineCount = 1]) =>
    FileEntry(path: path, kind: FileKind.text, hash: '', lineCount: lineCount);

List<String> namesIn(BoardGroup group) => [for (final row in group.rows) row.name];

void main() {
  group('the board of a project', () {
    final groups = boardOf([
      ...filesIn({'libs/common': 4, 'libs/config': 1, 'apps/auth': 2, 'apps/user': 9}),
      ...filesIn({'db': 2, 'db/schema': 3, 'test': 1, 'docs': 5}),
      file('README.md'),
    ]);

    test('gathers what stands in one folder, the largest first', () {
      expect(
        [for (final group in groups) (group.kind, group.folder)],
        [
          (GroupKind.area, 'apps'),
          (GroupKind.area, 'libs'),
          (GroupKind.area, 'db'),
          (GroupKind.others, null),
        ],
      );
      expect(namesIn(groups[0]), ['user', 'auth']);
      expect(namesIn(groups[1]), ['common', 'config']);
      expect(namesIn(groups[3]), ['docs', 'test', rootArea]);
    });

    test('tells the files of a folder apart from the folders in it', () {
      final [schema, own] = groups[2].rows;
      expect((schema.name, schema.isOwnFiles), ('schema', false));
      expect((own.part.path, own.isOwnFiles, own.size), ('db', true, 2));
    });

    test('calls everything folders when nothing can be gathered', () {
      final small = boardOf([
        ...filesIn({'src': 3, 'test': 1}),
        file('README.md'),
      ]);
      expect([for (final group in small) group.kind], [GroupKind.folders]);
      expect(namesIn(small.single), ['src', 'test', rootArea]);
    });
  });

  group('the board of a folder', () {
    final groups = boardOf([
      file('test/README.md', 75),
      file('test/refund.spec.ts', 339),
      ...filesIn({'test/smoke': 2, 'test/helpers': 6}),
      file('apps/main.ts'),
    ], folder: 'test');

    test('shows folders by their size, then files in the order to read them', () {
      expect([for (final group in groups) group.kind], [GroupKind.folders, GroupKind.files]);
      expect(namesIn(groups[0]), ['helpers', 'smoke']);
      expect(namesIn(groups[1]), ['README.md', 'refund.spec.ts']);
    });

    test('measures a folder in files and a file in lines', () {
      expect([for (final row in groups[0].rows) row.size], [6, 2]);
      expect([for (final row in groups[1].rows) row.size], [75, 339]);
      expect(mostOf(groups), (files: 6, lines: 339));
    });
  });

  test('names what carries the most inside a folder', () {
    final [group] = boardOf([
      file('src/main.ts', 500),
      file('src/index.ts', 2),
      ...filesIn({'src/sale': 5, 'src/stock': 9}),
    ]);
    expect(namesInside(group.rows.single.part), ['stock', 'sale', 'main.ts', 'index.ts']);
  });

  test('names tests last, however long they are', () {
    final [group] = boardOf([
      file('src/sale.service.ts', 80),
      file('src/sale.service.pglite-spec.ts', 900),
      file('src/sale_test.dart', 700),
      file('src/sale.dto.ts', 20),
    ]);
    expect(namesInside(group.rows.single.part).take(2), ['sale.service.ts', 'sale.dto.ts']);
  });

  test('has lines below the names unless a folder holds too many files', () {
    expect(boardOf(filesIn({'a/b': 40}), folder: 'a/b').single.hasLines, isTrue);
    expect(boardOf(filesIn({'a/b': 41}), folder: 'a/b').single.hasLines, isFalse);
    expect(
      boardOf(filesIn({for (var n = 0; n < 60; n++) 'a/$n': 1}), folder: 'a').single.hasLines,
      isTrue,
    );
  });

  test('is a wave for many files in folders, and names everything else', () {
    expect(isShownAsWave(filesIn({'src/a': 60, 'src/b': 41}), null), isTrue);
    expect(isShownAsWave(filesIn({'src/a': 60, 'src/b': 41}), 'src'), isTrue);
    expect(isShownAsWave(filesIn({'src/a': 60, 'src/b': 40}), 'src'), isFalse);
    expect(isShownAsWave(filesIn({'src/a': 9}), null), isFalse);
    expect(isShownAsWave(filesIn({'db/migrations': 300}), 'db/migrations'), isFalse);
  });

  group('the columns', () {
    BoardGroup groupOf(String folder, int count) => BoardGroup(
      kind: GroupKind.area,
      folder: folder,
      rows: [
        for (var index = 0; index < count; index++)
          BoardRow(
            part: ProjectPart(path: '$folder/$index', name: '$index', files: const []),
            name: '$index',
          ),
      ],
    );

    List<List<(String?, int)>> arrange(List<int> counts, {double height = 480, int most = 3}) => [
      for (final column in columnsOf(
        [for (final (index, count) in counts.indexed) groupOf('g$index', count)],
        height: height,
        most: most,
        rowHeightOf: (_) => 46,
        extraOf: (_) => 0,
      ))
        [for (final slice in column) (slice.group.folder, slice.rows.length)],
    ];

    test('give each group its own column while there are enough', () {
      expect(arrange([2, 9]), [
        [('g0', 2)],
        [('g1', 9)],
      ]);
    });

    test('put short groups below each other and keep a group in one piece', () {
      expect(arrange([10, 3, 4, 9]), [
        [('g0', 10)],
        [('g1', 3), ('g2', 4)],
        [('g3', 9)],
      ]);
    });

    test('are arranged at once, however many groups there are', () {
      final watch = Stopwatch()..start();
      expect(arrange(List.filled(60, 1)).expand((column) => column), hasLength(60));
      expect(watch.elapsed, lessThan(const Duration(milliseconds: 500)));
    }, timeout: const Timeout(Duration(seconds: 20)));

    test('carry a long group on in the next column', () {
      expect(arrange([3, 16]), [
        [('g0', 3)],
        [('g1', 8)],
        [('g1', 8)],
      ]);
    });

    test('use a free column before anything has to be scrolled', () {
      expect(arrange([2, 11]), [
        [('g0', 2)],
        [('g1', 6)],
        [('g1', 5)],
      ]);
    });

    test('rather scroll a little than tear a group into the column of another', () {
      expect(arrange([10, 3, 4, 9], height: 420), [
        [('g0', 10)],
        [('g1', 3), ('g2', 4)],
        [('g3', 9)],
      ]);
    });

    test('grow longer together when the window cannot hold everything', () {
      final columns = arrange([72, 11]);
      expect(columns, hasLength(3));
      final rows = [
        for (final column in columns)
          [for (final (_, count) in column) count].reduce((a, b) => a + b),
      ];
      expect(rows.reduce((a, b) => a + b), 83);
      expect(rows.every((count) => (count - 83 / 3).abs() < 4), isTrue);
    });

    test('are fewer in a narrow window', () {
      expect(arrange([10, 3, 4, 9], most: 1), [
        [('g0', 10), ('g1', 3), ('g2', 4), ('g3', 9)],
      ]);
    });
  });
}
