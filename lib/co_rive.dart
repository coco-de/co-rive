/// A Dart library for programmatically creating Rive (.riv) animation files.
///
/// Generate artboards, shapes, animations, and state machines in pure Dart.
///
/// ## Quick Start
///
/// ```dart
/// import 'package:co_rive/co_rive.dart';
///
/// void main() async {
///   final file = RiveFileBuilder();
///   final artboard = file.addArtboard(
///     name: 'MyArtboard',
///     width: 500,
///     height: 500,
///   );
///
///   // Add shapes
///   artboard.addRectangle(
///     x: 100, y: 100,
///     shapeWidth: 200, shapeHeight: 200,
///     fill: RiveColor.fromHex('#FF6B6B'),
///     cornerRadius: 16,
///   );
///
///   artboard.addCircle(
///     x: 350, y: 350,
///     radius: 50,
///     fill: RiveColor.fromHex('#6B9DFF'),
///     stroke: RiveColor.black,
///     strokeWidth: 2,
///   );
///
///   // Export
///   await file.exportToFile('my_animation.riv');
/// }
/// ```
library co_rive;

// Binary layer
export 'src/binary/binary_reader.dart';
export 'src/binary/binary_writer.dart';

// Core definitions
export 'src/core/core_properties.dart';
export 'src/core/core_types.dart';
export 'src/core/property_types.dart';

// Model
export 'src/model/enums.dart';
export 'src/model/riv_object.dart';

// Builders
export 'src/builder/artboard_builder.dart';
export 'src/builder/rive_file_builder.dart';

// Serializer
export 'src/serializer/riv_file_writer.dart';

// Parser (JSON → RiveFileBuilder)
export 'src/parser/scene_parser.dart';
