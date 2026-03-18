import '../core/property_types.dart';

/// A single property value within a Rive object.
class RivProperty {
  const RivProperty(this.key, this.type, this.value);

  /// The unique property key (from [CoreProperty]).
  final int key;

  /// The backing type for serialization.
  final PropertyType type;

  /// The property value. Type depends on [type]:
  /// - [PropertyType.uint]: [int]
  /// - [PropertyType.string]: [String]
  /// - [PropertyType.float]: [double]
  /// - [PropertyType.color]: [int] (ARGB)
  final Object value;
}

/// Base class for all serializable Rive objects.
///
/// A Rive object has a type key and a list of properties.
/// In the binary format, it's encoded as:
/// ```
/// varuint(typeKey) → [property, property, ...] → varuint(0)
/// ```
class RivObject {
  RivObject(this.typeKey, [List<RivProperty>? properties])
      : properties = properties ?? [];

  /// The core type key identifying this object class.
  final int typeKey;

  /// Properties to serialize. Only non-default values need to be included.
  final List<RivProperty> properties;

  /// Adds a uint/bool property.
  void addUint(int key, int value) {
    properties.add(RivProperty(key, PropertyType.uint, value));
  }

  /// Adds a float/double property.
  void addFloat(int key, double value) {
    properties.add(RivProperty(key, PropertyType.float, value));
  }

  /// Adds a string property.
  void addString(int key, String value) {
    properties.add(RivProperty(key, PropertyType.string, value));
  }

  /// Adds a color property (ARGB uint32).
  void addColor(int key, int argb) {
    properties.add(RivProperty(key, PropertyType.color, argb));
  }
}
