import 'package:obelus_core/obelus_core.dart';
import 'package:test/test.dart';

List<FileEntry> filesAt(List<String> paths) => [
  for (final path in sortForReading(paths))
    FileEntry(path: path, kind: FileKind.text, hash: '', lineCount: 1),
];

void main() {
  final files = filesAt([
    'libs/common/build.json',
    'libs/common/src/index.ts',
    'libs/common/src/money/round.ts',
    'libs/common/src/money/rate/world.ts',
    'libs/common/src/guard/role.ts',
    'db/client.ts',
    'db/migrations/0001.sql',
    'db/schema/sale.ts',
    'db/schema/user.ts',
    'README.md',
    'package.json',
  ]);

  Map<String, int> countsIn(String? folder) => {
    for (final part in partsOf(files, folder: folder)) part.path: part.files.length,
  };

  test('splits the project into its areas', () {
    expect(countsIn(null), {
      'libs/common': 5,
      'db': 1,
      'db/migrations': 1,
      'db/schema': 2,
      rootArea: 2,
    });
  });

  test('goes through a folder that only leads to the next one and leaves no file out', () {
    expect(countsIn('libs/common'), {
      'libs/common/build.json': 1,
      'libs/common/src/index.ts': 1,
      'libs/common/src/guard': 1,
      'libs/common/src/money': 2,
    });
  });

  test('names a part after the place where the folder branches', () {
    expect(
      [for (final part in partsOf(files, folder: 'libs/common')) part.name],
      ['build.json', 'index.ts', 'guard', 'money'],
    );
    expect(
      [
        for (final part in partsOf(
          filesAt(['a/one.ts', 'a/b/two.ts', 'a/b/c/three.ts', 'a/b/d/four.ts']),
          folder: 'a',
        ))
          part.name,
      ],
      ['one.ts', 'two.ts', 'c', 'd'],
    );
  });

  test('shows the files beside the folders', () {
    final [client, migrations, schema] = partsOf(files, folder: 'db');
    expect((client.path, client.isFile), ('db/client.ts', true));
    expect((migrations.path, migrations.isFile), ('db/migrations', false));
    expect((schema.path, schema.isFile), ('db/schema', false));
  });

  test('opens a folder without folders into its files', () {
    final parts = partsOf(files, folder: 'db/schema');
    expect(parts.map((part) => part.path), ['db/schema/sale.ts', 'db/schema/user.ts']);
    expect(parts.every((part) => part.isFile), isTrue);
  });

  test('opens the root into the files that lie there', () {
    expect(countsIn(rootArea), {'README.md': 1, 'package.json': 1});
  });

  test('has nothing to show of a folder that is gone', () {
    expect(partsOf(files, folder: 'libs/gone'), isEmpty);
  });
}
