import 'dart:io';
import 'package:args/args.dart';
import 'package:gpth/interactive.dart' as interactive;
import 'package:gpth/utils.dart';

const helpText = """GooglePhotosTakeoutHelper v$version - The Dart successor

gpth is ment to help you with exporting your photos from Google Photos.

First, go to https://takeout.google.com/ , deselect all and select only Photos.
When ready, download all .zips, and extract them into *one* folder.
""";

class GpthCli {
  static ArgParser getParser() {
    return ArgParser()
      ..addFlag('help', abbr: 'h', negatable: false)
      ..addOption(
        'fix',
        help: 'Folder with any photos to fix dates. '
            'This skips whole "GoogleTakeout" procedure.'
            'It is here because gpth has some cool heuristics to determine date '
            'of a photo, and this can be handy in many situations :)',
      )
      ..addFlag('interactive',
          help: 'Use interactive mode. Type this in case auto-detection fails, '
              'or you *really* want to combine advanced options with prompts')
      ..addOption('input',
          abbr: 'i', help: 'Input folder with *all* takeouts *extracted*. ')
      ..addOption('output',
          abbr: 'o', help: 'Output folder where all photos will land')
      ..addOption(
        'albums',
        help: 'What to do about albums?',
        allowed: interactive.albumOptions.keys,
        allowedHelp: interactive.albumOptions,
        defaultsTo: 'shortcut',
      )
      ..addOption('divide-to-dates',
          help: 'Divide output to folders by nothing/year/month/day',
          allowed: ['0', '1', '2', '3'],
          defaultsTo: '0',)
      ..addFlag('skip-extras', help: 'Skip extra images (like -edited etc)')
      ..addFlag(
        'guess-from-name',
        help: 'Try to guess file dates from their names',
        defaultsTo: true,
      )
      ..addFlag(
        'copy',
        help: "Copy files instead of moving them.\n"
            "This is usually slower, and uses extra space, "
            "but doesn't break your input folder",
      )
      ..addFlag(
        'modify-json',
        help: 'Delete the "supplemental-metadata" suffix from '
        '.json files to ensure that script works correctly',
        defaultsTo: true,
      )
      ..addFlag(
        'transform-pixel-mp',
        help: 'Transform Pixel .MP or .MV extensions to ".mp4"'
      )
      ..addFlag(
        'update-creation-time',
        help: "Set creation time equal to the last "
        'modification date at the end of the program.'
        'Only Windows supported'
      )
      ..addOption('limit-filesize',
          help: 'Enforces a maximum size of $maxFileSizeInMB MB per file to create hash for systems with low RAM.',
          allowed: ['0', '1', '2'],
          allowedHelp: {
            '0': 'No limit',
            '1': 'Use alternate hashing for files > $maxFileSizeInMB MB. May skip moving nearly identical files',
            '2': 'Skip hashing for files > $maxFileSizeInMB MB. May produce duplicates in shortcut mode',
          },
          defaultsTo: '0',
      );
  }

  static Map<String, dynamic> parseArgs(List<String> arguments) {
    final parser = getParser();
    final args = <String, dynamic>{};
    try {
      final res = parser.parse(arguments);
      for (final key in res.options) {
        args[key] = res[key];
      }
      interactive.indeed =
          args['interactive'] || (res.arguments.isEmpty && stdin.hasTerminal);
      return args;
    } on FormatException catch (e) {
      error('$e');
      quit(2);
    } catch (e) {
      error('$e');
      quit(100);
    }
  }
}
