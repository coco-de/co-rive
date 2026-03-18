import 'dart:io';
import 'dart:typed_data';

import '../core/core_types.dart';
import '../model/riv_object.dart';
import '../serializer/riv_file_writer.dart';
import 'artboard_builder.dart';

/// Top-level builder for creating complete .riv files.
///
/// ## Example
///
/// ```dart
/// final file = RiveFileBuilder();
/// final artboard = file.addArtboard(
///   name: 'MyArtboard',
///   width: 500,
///   height: 500,
/// );
///
/// artboard.addRectangle(
///   x: 100, y: 100,
///   shapeWidth: 200, shapeHeight: 200,
///   fill: RiveColor.fromHex('#FF6B6B'),
/// );
///
/// await file.exportToFile('output.riv');
/// ```
class RiveFileBuilder {
  RiveFileBuilder({this.fileId = 0});

  /// Unique identifier for this file.
  final int fileId;

  final List<ArtboardBuilder> _artboards = [];

  /// Creates a new artboard and returns its builder.
  ///
  /// Component IDs are assigned sequentially: Backboard=0, first Artboard=1,
  /// and all children follow. This matches how the Rive runtime reads objects.
  ArtboardBuilder addArtboard({
    required String name,
    required double width,
    required double height,
    double originX = 0.0,
    double originY = 0.0,
  }) {
    // Backboard is ID 0, first artboard starts at 1.
    // Each subsequent artboard would start after the previous one's objects.
    final startId = 1 + _artboards.fold<int>(
      0,
      (sum, ab) => sum + ab.objects.length + 1, // +1 for the artboard itself
    );
    final artboard = ArtboardBuilder(
      name: name,
      width: width,
      height: height,
      originX: originX,
      originY: originY,
      componentIdStart: startId,
    );
    _artboards.add(artboard);
    return artboard;
  }

  /// Builds all artboards and serializes to a .riv binary.
  Uint8List build() {
    final allObjects = <RivObject>[];

    // Backboard MUST be the first object in every .riv file.
    // It's the root container for artboards (type key 23).
    allObjects.add(RivObject(CoreType.backboard));

    for (final artboard in _artboards) {
      allObjects.addAll(artboard.build());
    }

    return RivFileWriter().serialize(allObjects, fileId: fileId);
  }

  /// Builds and writes the .riv file to disk.
  Future<void> exportToFile(String path) async {
    final bytes = build();
    await File(path).writeAsBytes(bytes);
  }

  /// Builds and writes the .riv file to disk synchronously.
  void exportToFileSync(String path) {
    final bytes = build();
    File(path).writeAsBytesSync(bytes);
  }
}
