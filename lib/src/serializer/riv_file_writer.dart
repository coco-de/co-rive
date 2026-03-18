import 'dart:typed_data';

import '../binary/binary_writer.dart';
import '../core/core_properties.dart';
import '../core/property_types.dart';
import '../model/riv_object.dart';

/// Rive file format constants.
abstract final class RivFormat {
  /// File fingerprint: ASCII "RIVE"
  static const List<int> fingerprint = [0x52, 0x49, 0x56, 0x45];

  /// Current major format version.
  static const int majorVersion = 7;

  /// Current minor format version.
  static const int minorVersion = 0;
}

/// Serializes [RivObject] trees into the .riv binary format.
///
/// ## File structure
///
/// ```
/// [Header]
///   4 bytes: "RIVE" fingerprint
///   varuint: major version
///   varuint: minor version
///   varuint: file ID
///
/// [Table of Contents]
///   varuint sequence: property keys used in this file (terminated by 0)
///   bit pairs: 2-bit type code for each property
///
/// [Objects]
///   for each object:
///     varuint: object type key
///     for each property:
///       varuint: property key
///       value: encoded per type
///     varuint: 0 (end of properties)
/// ```
class RivFileWriter {
  /// Serializes a list of [RivObject]s into a complete .riv file.
  ///
  /// [fileId] is a unique identifier for this file (defaults to 0).
  Uint8List serialize(List<RivObject> objects, {int fileId = 0}) {
    // Collect all unique property keys used across all objects.
    final usedProperties = _collectProperties(objects);

    final writer = BinaryWriter();

    // --- Header ---
    _writeHeader(writer, fileId);

    // --- Table of Contents ---
    _writeTableOfContents(writer, usedProperties);

    // --- Objects ---
    for (final object in objects) {
      _writeObject(writer, object);
    }

    return writer.toBytes();
  }

  /// Writes the file header.
  void _writeHeader(BinaryWriter writer, int fileId) {
    // Fingerprint: "RIVE"
    for (final byte in RivFormat.fingerprint) {
      writer.writeByte(byte);
    }
    // Major version
    writer.writeVarUint(RivFormat.majorVersion);
    // Minor version
    writer.writeVarUint(RivFormat.minorVersion);
    // File ID
    writer.writeVarUint(fileId);
  }

  /// Writes the Table of Contents (property type definitions).
  ///
  /// The ToC lets runtimes understand how to skip unknown properties:
  /// 1. List of property keys as varuints, terminated by 0
  /// 2. 2-bit type codes packed into bytes (LSB first)
  void _writeTableOfContents(
    BinaryWriter writer,
    Map<int, PropertyType> usedProperties,
  ) {
    final sortedKeys = usedProperties.keys.toList()..sort();

    // Write property keys terminated by 0
    for (final key in sortedKeys) {
      writer.writeVarUint(key);
    }
    writer.writeVarUint(0); // terminator

    // Write 2-bit type codes packed into bytes
    // Each byte holds 4 type codes (2 bits each), LSB first
    var currentByte = 0;
    var bitOffset = 0;

    for (final key in sortedKeys) {
      final type = usedProperties[key]!;
      currentByte |= (type.code & 0x3) << bitOffset;
      bitOffset += 2;

      if (bitOffset >= 8) {
        writer.writeByte(currentByte);
        currentByte = 0;
        bitOffset = 0;
      }
    }

    // Flush remaining bits
    if (bitOffset > 0) {
      writer.writeByte(currentByte);
    }
  }

  /// Writes a single object with its properties.
  void _writeObject(BinaryWriter writer, RivObject object) {
    // Object type key
    writer.writeVarUint(object.typeKey);

    // Properties
    for (final prop in object.properties) {
      // Property key
      writer.writeVarUint(prop.key);

      // Value (encoded by type)
      switch (prop.type) {
        case PropertyType.uint:
          writer.writeVarUint(prop.value as int);
        case PropertyType.string:
          writer.writeString(prop.value as String);
        case PropertyType.float:
          writer.writeFloat32((prop.value as num).toDouble());
        case PropertyType.color:
          writer.writeColor(prop.value as int);
      }
    }

    // Property terminator
    writer.writeVarUint(0);
  }

  /// Collects all unique property keys and their types from the objects.
  Map<int, PropertyType> _collectProperties(List<RivObject> objects) {
    final result = <int, PropertyType>{};

    for (final obj in objects) {
      for (final prop in obj.properties) {
        // If already registered, verify consistency
        if (result.containsKey(prop.key)) {
          assert(
            result[prop.key] == prop.type,
            'Property key ${prop.key} has conflicting types: '
            '${result[prop.key]} vs ${prop.type}',
          );
        }
        result[prop.key] = prop.type;
      }
    }

    return result;
  }
}
