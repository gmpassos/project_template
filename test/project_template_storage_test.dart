import 'dart:io';
import 'dart:typed_data';

import 'package:path/path.dart' as pack_path;
import 'package:project_template/project_template.dart';
import 'package:project_template/src/project_template_storage_io.dart';
import 'package:test/test.dart';

void main() {
  group('StorageMemory', () {
    test('content types', () async {
      var storage = StorageMemory();
      storage.addFile('d', 'string.txt', 'abc');
      storage.addFile('d', 'bytes.bin', Uint8List.fromList([100, 101]));
      // A plain `List<int>` (not a `Uint8List`) used to recurse forever.
      storage.addFile('d', 'list.bin', <int>[120, 121]);

      var s = storage.getFile('d', 'string.txt')!;
      expect(await s.getContentAsString(), equals('abc'));
      expect(await s.getContentAsBytes(), equals([97, 98, 99]));

      var b = storage.getFile('d', 'bytes.bin')!;
      expect(await b.getContentAsString(), equals('de'));
      expect(await b.getContentAsBytes(), equals([100, 101]));

      var l = storage.getFile('d', 'list.bin')!;
      expect(await l.getContentAsString(), equals('xy'));
      var lBytes = await l.getContentAsBytes();
      expect(lBytes, isA<Uint8List>());
      expect(lBytes, equals([120, 121]));

      expect(
        await storage.readFileContent('d', 'list.bin'),
        equals([120, 121]),
      );
      expect(await s.getType(), equals('text/plain'));
      expect(await b.getType(), equals('application/octet-stream'));

      expect(s.toString(), contains('string.txt'));
      expect(storage.toString(), startsWith('StorageMemory{'));
    });

    test('ignorePaths / ignoreFiles', () {
      var storage = StorageMemory();
      storage.addFile('a', 'keep.txt', '1');
      storage.addFile('a', '.DS_Store', '2');
      storage.addFile('a', 'x.tmp', '3');
      storage.addFile('build', 'out.txt', '4');
      storage.addFile('cache', 'c.txt', '5');

      storage.ignoreFiles.add('.DS_Store');
      storage.ignoreFiles.add(RegExp(r'\.tmp$'));
      storage.ignorePaths.add('cache/c.txt');
      storage.ignorePaths.add(RegExp(r'^build/'));

      expect(storage.listFilesPaths(), equals(['a/keep.txt']));
      expect(storage.isIgnoredFile('z/.DS_Store'), isTrue);
      expect(storage.isIgnoredFile('z/keep.txt'), isFalse);
      expect(storage.isIgnoredPath('build/x'), isTrue);
      expect(storage.isIgnoredPath('a/x'), isFalse);
    });

    test('FileStorage path factories and saveAt', () async {
      var storage = StorageMemory();

      var rel = FileStorage.fromRelativePath(storage, 'dir/sub/f.txt');
      expect(rel.directory, equals('dir/sub'));
      expect(rel.name, equals('f.txt'));
      expect(rel.path, equals('dir/sub/f.txt'));

      var abs = FileStorage.fromAbsolutePath(storage, 'dir/g.txt');
      expect(abs.path, equals('dir/g.txt'));

      storage.addFile('src', 'h.txt', 'H');
      var saved = await storage.getFile('src', 'h.txt')!.saveAt('out');
      expect(saved, equals('out/src/h.txt'));
      expect(
        await storage.getFile('out/src', 'h.txt')!.getContentAsString(),
        equals('H'),
      );

      expect(storage.removeFile('src', 'h.txt'), isTrue);
      expect(storage.removeFile('src', 'h.txt'), isFalse);
    });
  });

  group('StorageIO', () {
    late Directory tempDir;

    setUp(() {
      tempDir = Directory.systemTemp.createTempSync('project_template-io');
    });

    tearDown(() {
      if (tempDir.existsSync()) tempDir.deleteSync(recursive: true);
    });

    test('save, list, read', () async {
      var storage = StorageIO.directory(tempDir, 'root');
      expect(storage.root.path, equals(pack_path.join(tempDir.path, 'root')));

      var saved = await storage.saveFileContent(
        'a/b',
        'f.txt',
        Uint8List.fromList('Hi'.codeUnits),
      );
      expect(
        saved,
        equals(pack_path.join(tempDir.path, 'root', 'a', 'b', 'f.txt')),
      );

      // A file at the storage root (parent == root):
      await storage.saveFileContent('', 'r.txt', Uint8List.fromList([65]));

      var storage2 = StorageIO.directoryPath(storage.root.path);
      expect(storage2.listFilesPaths()..sort(), equals(['a/b/f.txt', 'r.txt']));

      var f = storage2.listFiles().firstWhere((f) => f.name == 'f.txt');
      expect(f.directory, equals('a/b'));
      expect(await f.getContentAsString(), equals('Hi'));
      expect(storage2.toString(), contains('StorageIO{root:'));
    });

    test('toRelativeDirectory outside root', () {
      var storage = StorageIO(tempDir);
      expect(
        () => storage.toRelativeDirectory('/other/path/x'),
        throwsA(isA<StateError>()),
      );
    });

    test('saveFileContent failure returns null', () async {
      // A file where a directory is expected makes `createSync` fail:
      var blocker = File(pack_path.join(tempDir.path, 'blocker'))
        ..writeAsStringSync('x');
      var storage = StorageIO(Directory(blocker.path));
      var saved = await storage.saveFileContent(
        'd',
        'f.txt',
        Uint8List.fromList([1]),
      );
      expect(saved, isNull);
    });
  });
}
