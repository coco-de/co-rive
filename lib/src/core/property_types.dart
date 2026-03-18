/// Backing types for Rive properties in the Table of Contents (ToC).
///
/// Each property in a .riv file has a 2-bit type code in the ToC
/// that tells the runtime how to skip/read its value.
enum PropertyType {
  /// Uint or Bool — varuint encoded
  uint(0),

  /// String — varuint length + UTF-8 bytes
  string(1),

  /// Float — 4 bytes IEEE 754
  float(2),

  /// Color — 4 bytes ARGB
  color(3);

  const PropertyType(this.code);

  /// 2-bit code used in the ToC bit array.
  final int code;
}
