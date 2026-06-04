import 'dart:convert';
import 'dart:io';

import 'package:collection/collection.dart';
import 'package:gpth/extras.dart' as extras;
import 'package:gpth/utils.dart';
import 'package:path/path.dart' as p;
import 'package:unorm_dart/unorm_dart.dart' as unorm;

/// Result of JSON extraction
class JsonExtractionResult {
  final DateTime? date;
  final double? latitude;
  final double? longitude;
  final double? altitude;

  JsonExtractionResult({
    this.date,
    this.latitude,
    this.longitude,
    this.altitude,
  });
}

/// Finds corresponding json file with info and gets info from it
Future<JsonExtractionResult?> jsonExtractor(File file, {bool tryhard = false}) async {
  final jsonFile = await _jsonForFile(file, tryhard: tryhard);
  if (jsonFile == null) return null;
  try {
    final data = jsonDecode(await jsonFile.readAsString());
    DateTime? date;
    if (data['photoTakenTime'] != null) {
      final epoch = int.parse(data['photoTakenTime']['timestamp'].toString());
      date = DateTime.fromMillisecondsSinceEpoch(epoch * 1000);
    }

    double? lat, lng, alt;
    if (data['geoData'] != null) {
      lat = double.tryParse(data['geoData']['latitude'].toString());
      lng = double.tryParse(data['geoData']['longitude'].toString());
      alt = double.tryParse(data['geoData']['altitude'].toString());
      // Google Photos uses 0.0, 0.0 for unknown location sometimes
      if (lat == 0.0 && lng == 0.0) {
        lat = null;
        lng = null;
        alt = null;
      }
    }

    return JsonExtractionResult(
      date: date,
      latitude: lat,
      longitude: lng,
      altitude: alt,
    );
  } on FormatException catch (_) {
    return null;
  } on FileSystemException catch (_) {
    return null;
  } on NoSuchMethodError catch (_) {
    return null;
  }
}

Future<File?> _jsonForFile(File file, {required bool tryhard}) async {
  final dir = Directory(p.dirname(file.path));
  var name = p.basename(file.path);
  for (final method in [
    (String s) => s,
    _shortenName,
    _bracketSwap,
    _removeExtra,
    _noExtension,
    if (tryhard) ...[
      _removeExtraRegex,
      _removeDigit,
    ]
  ]) {
    final jsonFile = File(p.join(dir.path, '${method(name)}.json'));
    if (await jsonFile.exists()) return jsonFile;
  }
  return null;
}

String _noExtension(String filename) =>
    p.basenameWithoutExtension(File(filename).path);

String _removeDigit(String filename) =>
    filename.replaceAll(RegExp(r'\(\d\)\.'), '.');

String _removeExtra(String filename) {
  filename = unorm.nfc(filename);
  for (final extra in extras.extraFormats) {
    if (filename.contains(extra)) {
      return filename.replaceLast(extra, '');
    }
  }
  return filename;
}

String _removeExtraRegex(String filename) {
  filename = unorm.nfc(filename);
  final matches = RegExp(r'(?<extra>-[A-Za-zÀ-ÖØ-öø-ÿ]+(\(\d\))?)\.\w+$')
      .allMatches(filename);
  if (matches.length == 1) {
    return filename.replaceAll(matches.first.namedGroup('extra')!, '');
  }
  return filename;
}

String _shortenName(String filename) => '$filename.json'.length > 51
    ? filename.substring(0, 51 - '.json'.length)
    : filename;

String _bracketSwap(String filename) {
  final match = RegExp(r'\(\d+\)\.').allMatches(filename).lastOrNull;
  if (match == null) return filename;
  final bracket = match.group(0)!.replaceAll('.', '');
  final withoutBracket = filename.replaceLast(bracket, '');
  return '$withoutBracket$bracket';
}
