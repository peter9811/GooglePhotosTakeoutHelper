import 'dart:io';
import 'package:test/test.dart';
import 'package:gpth/date_extractors/json_extractor.dart';
import 'package:path/path.dart' as p;

void main() {
  group('JSON Extractor GPS', () {
    late File tempFile;
    late File jsonFile;

    setUp(() async {
      tempFile = File(p.join(Directory.systemTemp.path, 'test_image.jpg'));
      await tempFile.writeAsString('fake image data');
      jsonFile = File(p.join(Directory.systemTemp.path, 'test_image.jpg.json'));
      await jsonFile.writeAsString('''
{
  "photoTakenTime": {
    "timestamp": "1600000000"
  },
  "geoData": {
    "latitude": 52.2297,
    "longitude": 21.0122,
    "altitude": 100.0
  }
}
''');
    });

    tearDown(() async {
      if (await tempFile.exists()) await tempFile.delete();
      if (await jsonFile.exists()) await jsonFile.delete();
    });

    test('extracts GPS data correctly', () async {
      final result = await jsonExtractor(tempFile);
      expect(result, isNotNull);
      expect(result!.date, DateTime.fromMillisecondsSinceEpoch(1600000000 * 1000));
      expect(result.latitude, 52.2297);
      expect(result.longitude, 21.0122);
      expect(result.altitude, 100.0);
    });

    test('handles missing geoData', () async {
      await jsonFile.writeAsString('''
{
  "photoTakenTime": {
    "timestamp": "1600000000"
  }
}
''');
      final result = await jsonExtractor(tempFile);
      expect(result, isNotNull);
      expect(result!.latitude, null);
    });

    test('ignores 0.0, 0.0 GPS coordinates', () async {
      await jsonFile.writeAsString('''
{
  "photoTakenTime": {
    "timestamp": "1600000000"
  },
  "geoData": {
    "latitude": 0.0,
    "longitude": 0.0,
    "altitude": 0.0
  }
}
''');
      final result = await jsonExtractor(tempFile);
      expect(result, isNotNull);
      expect(result!.latitude, null);
      expect(result.longitude, null);
    });
  });
}
