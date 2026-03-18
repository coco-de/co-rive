import 'dart:convert';
import 'dart:typed_data';

/// Low-level binary writer for Rive's .riv format.
///
/// Handles LEB128 varuint encoding, little-endian floats/ints,
/// and string serialization as specified in the Rive binary format.
class BinaryWriter {
  final BytesBuilder _buffer = BytesBuilder(copy: false);

  /// Current byte length of the written data.
  int get length => _buffer.length;

  /// Writes a single byte.
  void writeByte(int byte) {
    _buffer.addByte(byte & 0xFF);
  }

  /// Writes raw bytes.
  void writeBytes(Uint8List bytes) {
    _buffer.add(bytes);
  }

  /// Writes a variable-length unsigned integer using LEB128 encoding.
  ///
  /// LEB128 (Little Endian Base 128) encodes integers in 7-bit groups,
  /// with the high bit indicating whether more bytes follow.
  void writeVarUint(int value) {
    assert(value >= 0, 'VarUint must be non-negative');
    var v = value;
    do {
      var byte = v & 0x7F;
      v >>= 7;
      if (v != 0) {
        byte |= 0x80;
      }
      _buffer.addByte(byte);
    } while (v != 0);
  }

  /// Writes a 32-bit IEEE 754 float in little-endian byte order.
  void writeFloat32(double value) {
    final data = ByteData(4);
    data.setFloat32(0, value, Endian.little);
    _buffer.add(data.buffer.asUint8List());
  }

  /// Writes a 64-bit IEEE 754 double in little-endian byte order.
  void writeFloat64(double value) {
    final data = ByteData(8);
    data.setFloat64(0, value, Endian.little);
    _buffer.add(data.buffer.asUint8List());
  }

  /// Writes a 32-bit unsigned integer in little-endian byte order.
  void writeUint32(int value) {
    final data = ByteData(4);
    data.setUint32(0, value, Endian.little);
    _buffer.add(data.buffer.asUint8List());
  }

  /// Writes a 16-bit unsigned integer in little-endian byte order.
  void writeUint16(int value) {
    final data = ByteData(2);
    data.setUint16(0, value, Endian.little);
    _buffer.add(data.buffer.asUint8List());
  }

  /// Writes a UTF-8 string prefixed with its byte length as a varuint.
  void writeString(String value) {
    final bytes = utf8.encode(value);
    writeVarUint(bytes.length);
    _buffer.add(bytes);
  }

  /// Writes a color as a 32-bit unsigned integer (ARGB format).
  void writeColor(int argb) {
    writeUint32(argb);
  }

  /// Returns the accumulated bytes as a [Uint8List].
  Uint8List toBytes() {
    return _buffer.toBytes();
  }

  /// Resets the writer, discarding all written data.
  void reset() {
    _buffer.clear();
  }
}
