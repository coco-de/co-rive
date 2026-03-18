# co_rive

A Dart library for programmatically creating Rive (`.riv`) animation files.

Generate artboards, shapes, animations, and state machines entirely in code — no Rive Editor required.

## Features

- **Binary Writer** — LEB128 varuint, little-endian floats, Rive header/ToC
- **Shape Builder** — Rectangle, Ellipse, Circle, custom Path with vertices
- **Paint** — SolidColor fill and stroke with color helpers
- **Animation** — LinearAnimation with keyframes (double, color)
- **State Machine** — Layers, states, transitions, conditions (trigger/bool/number)
- **Pure Dart** — No native dependencies, runs anywhere Dart runs

## Quick Start

```dart
import 'package:co_rive/co_rive.dart';

void main() async {
  final file = RiveFileBuilder();

  final artboard = file.addArtboard(
    name: 'MyArtboard',
    width: 500,
    height: 500,
  );

  // Add a rounded rectangle
  final rectId = artboard.addRectangle(
    x: 250, y: 250,
    shapeWidth: 200, shapeHeight: 200,
    cornerRadius: 16,
    fill: RiveColor.fromHex('#FF6B6B'),
    stroke: RiveColor.black,
    strokeWidth: 2,
  );

  // Add bounce animation
  artboard.addAnimation(
    'bounce',
    fps: 60,
    durationFrames: 60,
    loop: LoopType.loop,
    animatedProperties: [
      AnimatedProperty(
        targetObjectId: rectId,
        propertyKey: CoreProperty.y,
        frame: 0,
        value: 250,
      ),
      AnimatedProperty(
        targetObjectId: rectId,
        propertyKey: CoreProperty.y,
        frame: 30,
        value: 180,
        interpolation: InterpolationType.cubic,
      ),
      AnimatedProperty(
        targetObjectId: rectId,
        propertyKey: CoreProperty.y,
        frame: 60,
        value: 250,
      ),
    ],
  );

  // Export .riv file
  await file.exportToFile('output.riv');
}
```

## CLI

co_rive includes a command-line tool for creating .riv files from JSON scene definitions.

### Install globally

```bash
dart pub global activate --source path .
```

### Commands

#### `co_rive init` — Generate a template JSON scene file

```bash
# Interactive template (shapes + animation + state machine)
co_rive init -o scene.json

# Minimal template (just shapes)
co_rive init -t minimal -o scene.json

# Loading spinner template
co_rive init -t loading -o loader.json
```

#### `co_rive create` — Build a .riv from JSON

```bash
co_rive create -i scene.json -o output.riv
co_rive create -i scene.json -o output.riv -v  # verbose
```

#### `co_rive inspect` — Inspect a .riv file

```bash
co_rive inspect -i output.riv
```

```
╔══════════════════════════════════════╗
║          .riv File Inspector          ║
╠══════════════════════════════════════╣
║  File:     output.riv                ║
║  Size:     1.2 KB                    ║
║  Format:   RIVE v7.0                 ║
║  File ID:  0                         ║
║  Properties: 12                      ║
╚══════════════════════════════════════╝
```

### JSON Scene Schema

```json
{
  "artboards": [{
    "name": "MyArtboard",
    "width": 500,
    "height": 500,
    "shapes": [
      { "type": "rectangle|circle|ellipse|path", "name": "...", "x": 0, "y": 0, "fill": "#hex", "stroke": "#hex" }
    ],
    "animations": [
      { "name": "bounce", "fps": 60, "duration": 60, "loop": "loop|oneShot|pingPong",
        "keyframes": [{ "target": "shapeName", "property": "x|y|rotation|scaleX|opacity", "frame": 0, "value": 0 }]
      }
    ],
    "stateMachines": [
      { "name": "SM", "inputs": [{ "name": "tap", "type": "trigger|bool|number" }],
        "layers": [{ "name": "Layer", "states": [...], "transitions": [...] }]
      }
    ]
  }]
}
```

## Architecture

```
bin/
└── co_rive.dart                # CLI entry point (create, init, inspect)
lib/
├── co_rive.dart                # Public API exports
└── src/
    ├── binary/
    │   ├── binary_writer.dart  # LEB128, float, string encoding
    │   └── binary_reader.dart  # LEB128, float, string decoding
    ├── core/
    │   ├── core_types.dart     # Object type keys (Artboard=1, Shape=3, etc.)
    │   ├── core_properties.dart # Property keys (x=13, y=14, etc.)
    │   └── property_types.dart  # Backing types (uint, string, float, color)
    ├── model/
    │   ├── riv_object.dart     # Base serializable object
    │   └── enums.dart          # LoopType, InterpolationType, StrokeCap, etc.
    ├── builder/
    │   ├── rive_file_builder.dart  # Top-level file builder
    │   └── artboard_builder.dart   # Shape/animation/SM builder
    ├── parser/
    │   └── scene_parser.dart   # JSON scene → RiveFileBuilder
    └── serializer/
        └── riv_file_writer.dart    # .riv binary serializer
```

## .riv Binary Format

The library implements Rive's binary format (major version 7):

1. **Header**: `RIVE` fingerprint + major/minor version + file ID
2. **Table of Contents**: Property keys → 2-bit type codes
3. **Objects**: Type key → property list → null terminator

## Development

```bash
# Get dependencies
dart pub get

# Run tests
dart test

# Run example
dart run example/main.dart
```

## Roadmap

- [ ] Gradient fills (linear, radial)
- [ ] Text objects
- [ ] Nested artboards
- [ ] Bones/Mesh/Skinning
- [ ] .riv file reader (import existing files)
- [ ] MCP server wrapper

## License

MIT
