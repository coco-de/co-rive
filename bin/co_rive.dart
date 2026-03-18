import 'dart:io';

import 'package:args/args.dart';
import 'package:args/command_runner.dart';
import 'package:co_rive/co_rive.dart';
import 'package:co_rive/src/parser/scene_parser.dart';

void main(List<String> arguments) async {
  final runner = CommandRunner<void>(
    'co_rive',
    'Programmatically create Rive (.riv) animation files.',
  )
    ..addCommand(CreateCommand())
    ..addCommand(InitCommand())
    ..addCommand(InspectCommand());

  try {
    await runner.run(arguments);
  } on UsageException catch (e) {
    stderr.writeln(e.message);
    stderr.writeln(e.usage);
    exit(64);
  } catch (e) {
    stderr.writeln('Error: $e');
    exit(1);
  }
}

/// `co_rive create` — Creates a .riv file from a JSON scene definition.
class CreateCommand extends Command<void> {
  @override
  String get name => 'create';

  @override
  String get description => 'Create a .riv file from a JSON scene definition.';

  CreateCommand() {
    argParser
      ..addOption(
        'input',
        abbr: 'i',
        help: 'Path to the JSON scene file.',
        mandatory: true,
      )
      ..addOption(
        'output',
        abbr: 'o',
        help: 'Output .riv file path.',
        defaultsTo: 'output.riv',
      )
      ..addFlag(
        'verbose',
        abbr: 'v',
        help: 'Print detailed output.',
        negatable: false,
      );
  }

  @override
  Future<void> run() async {
    final inputPath = argResults!['input'] as String;
    final outputPath = argResults!['output'] as String;
    final verbose = argResults!['verbose'] as bool;

    final inputFile = File(inputPath);
    if (!inputFile.existsSync()) {
      stderr.writeln('Error: File not found: $inputPath');
      exit(1);
    }

    if (verbose) {
      stdout.writeln('Reading: $inputPath');
    }

    final jsonStr = await inputFile.readAsString();
    final parser = SceneParser();
    final fileBuilder = parser.parse(jsonStr);
    final bytes = fileBuilder.build();

    await File(outputPath).writeAsBytes(bytes);

    if (verbose) {
      stdout.writeln('Written: $outputPath (${bytes.length} bytes)');
    } else {
      stdout.writeln('Created $outputPath (${bytes.length} bytes)');
    }
  }
}

/// `co_rive init` — Generates a template JSON scene file.
class InitCommand extends Command<void> {
  @override
  String get name => 'init';

  @override
  String get description =>
      'Generate a template JSON scene file to get started.';

  InitCommand() {
    argParser
      ..addOption(
        'output',
        abbr: 'o',
        help: 'Output JSON file path.',
        defaultsTo: 'scene.json',
      )
      ..addOption(
        'template',
        abbr: 't',
        help: 'Template type: minimal, interactive, loading.',
        defaultsTo: 'interactive',
        allowed: ['minimal', 'interactive', 'loading'],
      );
  }

  @override
  Future<void> run() async {
    final outputPath = argResults!['output'] as String;
    final template = argResults!['template'] as String;

    final json = _getTemplate(template);
    await File(outputPath).writeAsString(json);
    stdout.writeln('Created $outputPath (template: $template)');
    stdout.writeln('Edit the file, then run: co_rive create -i $outputPath');
  }

  String _getTemplate(String template) {
    return switch (template) {
      'minimal' => _minimalTemplate,
      'interactive' => _interactiveTemplate,
      'loading' => _loadingTemplate,
      _ => _interactiveTemplate,
    };
  }
}

/// `co_rive inspect` — Inspects a .riv file header.
class InspectCommand extends Command<void> {
  @override
  String get name => 'inspect';

  @override
  String get description => 'Inspect a .riv file header and structure.';

  InspectCommand() {
    argParser.addOption(
      'input',
      abbr: 'i',
      help: 'Path to the .riv file.',
      mandatory: true,
    );
  }

  @override
  Future<void> run() async {
    final inputPath = argResults!['input'] as String;

    final file = File(inputPath);
    if (!file.existsSync()) {
      stderr.writeln('Error: File not found: $inputPath');
      exit(1);
    }

    final bytes = await file.readAsBytes();
    if (bytes.length < 8) {
      stderr.writeln('Error: File too small to be a valid .riv file');
      exit(1);
    }

    final reader = BinaryReader(bytes);

    // Fingerprint
    final fp = reader.readBytes(4);
    final fingerprint = String.fromCharCodes(fp);
    if (fingerprint != 'RIVE') {
      stderr.writeln('Error: Not a valid .riv file (fingerprint: $fingerprint)');
      exit(1);
    }

    // Version
    final major = reader.readVarUint();
    final minor = reader.readVarUint();
    final fileId = reader.readVarUint();

    // ToC — count properties
    final propertyKeys = <int>[];
    while (true) {
      final key = reader.readVarUint();
      if (key == 0) break;
      propertyKeys.add(key);
    }

    // Skip type bits
    final typeBytesCount = (propertyKeys.length * 2 + 7) ~/ 8;
    if (reader.remaining >= typeBytesCount) {
      reader.readBytes(typeBytesCount);
    }

    // Count objects
    var objectCount = 0;
    final typeCounts = <int, int>{};
    while (!reader.isFinished) {
      try {
        final typeKey = reader.readVarUint();
        if (typeKey == 0) break;
        objectCount++;
        typeCounts[typeKey] = (typeCounts[typeKey] ?? 0) + 1;

        // Skip properties
        while (!reader.isFinished) {
          final propKey = reader.readVarUint();
          if (propKey == 0) break;
          // We'd need the ToC to know how to skip values properly.
          // For now, just report what we can from the header.
          break; // Can't reliably skip without ToC parsing
        }
      } catch (_) {
        break;
      }
    }

    // Output
    stdout.writeln('╔══════════════════════════════════════╗');
    stdout.writeln('║          .riv File Inspector          ║');
    stdout.writeln('╠══════════════════════════════════════╣');
    stdout.writeln('║  File:     ${inputPath.padRight(26)}║');
    stdout.writeln('║  Size:     ${_formatBytes(bytes.length).padRight(26)}║');
    stdout.writeln('║  Format:   RIVE v$major.$minor${' ' * (21 - '$major.$minor'.length)}║');
    stdout.writeln('║  File ID:  ${fileId.toString().padRight(26)}║');
    stdout.writeln('║  Properties: ${propertyKeys.length.toString().padRight(24)}║');
    stdout.writeln('╚══════════════════════════════════════╝');

    if (propertyKeys.isNotEmpty) {
      stdout.writeln('\nProperty keys used: ${propertyKeys.join(', ')}');
    }
  }

  String _formatBytes(int bytes) {
    if (bytes < 1024) return '$bytes B';
    if (bytes < 1024 * 1024) return '${(bytes / 1024).toStringAsFixed(1)} KB';
    return '${(bytes / (1024 * 1024)).toStringAsFixed(1)} MB';
  }
}

// ------------------------------------------------------------------
// Templates
// ------------------------------------------------------------------

const _minimalTemplate = '''{
  "artboards": [
    {
      "name": "MyArtboard",
      "width": 500,
      "height": 500,
      "shapes": [
        {
          "type": "rectangle",
          "name": "Background",
          "x": 250,
          "y": 250,
          "width": 500,
          "height": 500,
          "fill": "#1A1A2E"
        },
        {
          "type": "circle",
          "name": "MainCircle",
          "x": 250,
          "y": 250,
          "radius": 60,
          "fill": "#E94560"
        }
      ]
    }
  ]
}
''';

const _interactiveTemplate = '''{
  "artboards": [
    {
      "name": "Interactive",
      "width": 500,
      "height": 500,
      "shapes": [
        {
          "type": "rectangle",
          "name": "Background",
          "x": 250,
          "y": 250,
          "width": 500,
          "height": 500,
          "fill": "#1A1A2E"
        },
        {
          "type": "circle",
          "name": "Button",
          "x": 250,
          "y": 250,
          "radius": 60,
          "fill": "#E94560",
          "stroke": "#FFFFFF",
          "strokeWidth": 2
        },
        {
          "type": "rectangle",
          "name": "Label",
          "x": 250,
          "y": 400,
          "width": 200,
          "height": 40,
          "cornerRadius": 8,
          "fill": "#16213E"
        }
      ],
      "animations": [
        {
          "name": "idle",
          "fps": 60,
          "duration": 60,
          "loop": "loop",
          "keyframes": []
        },
        {
          "name": "bounce",
          "fps": 60,
          "duration": 60,
          "loop": "loop",
          "keyframes": [
            { "target": "Button", "property": "y", "frame": 0,  "value": 250 },
            { "target": "Button", "property": "y", "frame": 15, "value": 200, "interpolation": "cubic" },
            { "target": "Button", "property": "y", "frame": 30, "value": 250, "interpolation": "cubic" },
            { "target": "Button", "property": "y", "frame": 45, "value": 200, "interpolation": "cubic" },
            { "target": "Button", "property": "y", "frame": 60, "value": 250, "interpolation": "cubic" },
            { "target": "Button", "property": "scaleX", "frame": 0,  "value": 1.0 },
            { "target": "Button", "property": "scaleX", "frame": 15, "value": 1.15, "interpolation": "cubic" },
            { "target": "Button", "property": "scaleX", "frame": 30, "value": 1.0,  "interpolation": "cubic" }
          ]
        }
      ],
      "stateMachines": [
        {
          "name": "InteractiveSM",
          "inputs": [
            { "name": "isActive", "type": "bool", "value": false },
            { "name": "tap",      "type": "trigger" }
          ],
          "layers": [
            {
              "name": "MainLayer",
              "states": [
                { "name": "Idle",     "animation": "idle" },
                { "name": "Bouncing", "animation": "bounce" }
              ],
              "transitions": [
                {
                  "duration": 300,
                  "conditions": [
                    { "input": "isActive", "type": "bool", "value": true }
                  ]
                },
                {
                  "duration": 300,
                  "conditions": [
                    { "input": "isActive", "type": "bool", "value": false }
                  ]
                }
              ]
            }
          ]
        }
      ]
    }
  ]
}
''';

const _loadingTemplate = '''{
  "artboards": [
    {
      "name": "Loading",
      "width": 200,
      "height": 200,
      "shapes": [
        {
          "type": "circle",
          "name": "Ring",
          "x": 100,
          "y": 100,
          "radius": 40,
          "stroke": "#6B9DFF",
          "strokeWidth": 4
        },
        {
          "type": "circle",
          "name": "Dot",
          "x": 100,
          "y": 60,
          "radius": 6,
          "fill": "#6B9DFF"
        }
      ],
      "animations": [
        {
          "name": "spin",
          "fps": 60,
          "duration": 60,
          "loop": "loop",
          "keyframes": [
            { "target": "Dot", "property": "rotation", "frame": 0,  "value": 0 },
            { "target": "Dot", "property": "rotation", "frame": 60, "value": 6.283, "interpolation": "linear" }
          ]
        }
      ],
      "stateMachines": [
        {
          "name": "LoadingSM",
          "inputs": [
            { "name": "isLoading", "type": "bool", "value": true }
          ],
          "layers": [
            {
              "name": "SpinLayer",
              "states": [
                { "name": "Spinning", "animation": "spin" }
              ],
              "transitions": []
            }
          ]
        }
      ]
    }
  ]
}
''';
