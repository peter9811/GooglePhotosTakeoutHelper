import 'dart:io';
import 'package:test/test.dart';
import 'package:gpth/date_extractors/json_extractor.dart';
import 'package:path/path.dart' as p;

void main() {
  group('JSON Extractor Patterns', () {
    late Directory tempDir;

    setUp(() async {
      tempDir = await Directory.systemTemp.createTemp('gpth_test_');
    });

    tearDown(() async {
      await tempDir.delete(recursive: true);
    });

    Future<File> createFiles(String mediaName, String jsonName) async {
      final mediaFile = File(p.join(tempDir.path, mediaName));
      await mediaFile.writeAsString('fake data');
      final jsonFile = File(p.join(tempDir.path, jsonName));
      await jsonFile.writeAsString('{"photoTakenTime": {"timestamp": "1600000000"}}');
      return mediaFile;
    }

    test('matches simple pattern', () async {
      final media = await createFiles('image.jpg', 'image.jpg.json');
      final result = await jsonExtractor(media);
      expect(result, isNotNull);
    });

    test('matches shortened name pattern (51 chars limit)', () async {
      // 47 chars + .jpg = 51 chars
      final longName = 'a' * 47;
      final media = await createFiles('$longName.jpg', '${longName.substring(0, 51-5)}.json');
      // Wait, _shortenName does filename.substring(0, 51 - '.json'.length)
      // which is 51 - 5 = 46.
      final result = await jsonExtractor(media);
      expect(result, isNotNull);
    });

    test('matches bracket swap pattern', () async {
      final media = await createFiles('image(1).jpg', 'image.jpg(1).json');
      final result = await jsonExtractor(media);
      expect(result, isNotNull);
    });

    test('matches no extension pattern', () async {
      final media = await createFiles('image.jpg', 'image.json');
      final result = await jsonExtractor(media);
      expect(result, isNotNull);
    });
  });
}
