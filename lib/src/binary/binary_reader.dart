import 'dart:convert';
import 'dart:typed_data';

/// Low-level binary reader for Rive's .riv format.
///
/// Mirrors [BinaryWriter] for round-trip verification.
class BinaryReader {
  final ByteData _data;
  int _position = 0;

  BinaryReader(Uint8List bytes)
      : _data = ByteData.sublistView(bytes);

  /// Current read position.
  int get position => _position;

  /// Whether all bytes have been consumed.
  bool get isFinished => _position >= _data.lengthInBytes;

  /// Remaining bytes.
  int get remaining => _data.lengthInBytes - _position;

  /// Reads a single byte.
  int readByte() {
    final value = _data.getUint8(_position);
    _position++;
    return value;
  }

  /// Reads [length] bytes.
  Uint8List readBytes(int length) {
    final bytes = Uint8List.sublistView(
      _data.buffer.asUint8List(),
      _data.offsetInBytes + _position,
      _data.offsetInBytes + _position + length,
    );
    _position += length;
    return bytes;
  }

  /// Reads a LEB128-encoded variable-length unsigned integer.
  int readVarUint() {
    var result = 0;
    var shift = 0;
    while (true) {
      final byte = readByte();
      result |= (byte & 0x7F) << shift;
      if ((byte & 0x80) == 0) break;
      shift += 7;
    }
    return result;
  }

  /// Reads a 32-bit IEEE 754 float in little-endian byte order.
  double readFloat32() {
    final value = _data.getFloat32(_position, Endian.little);
    _position += 4;
    return value;
  }

  /// Reads a 64-bit IEEE 754 double in little-endian byte order.
  double readFloat64() {
    final value = _data.getFloat64(_position, Endian.little);
    _position += 8;
    return value;
  }

  /// Reads a 32-bit unsigned integer in little-endian byte order.
  int readUint32() {
    final value = _data.getUint32(_position, Endian.little);
    _position += 4;
    return value;
  }

  /// Reads a 16-bit unsigned integer in little-endian byte order.
  int readUint16() {
    final value = _data.getUint16(_position, Endian.little);
    _position += 2;
    return value;
  }

  /// Reads a UTF-8 string prefixed with its byte length as a varuint.
  String readString() {
    final length = readVarUint();
    final bytes = readBytes(length);
    return utf8.decode(bytes);
  }

  /// Reads a color as a 32-bit unsigned integer (ARGB format).
  int readColor() {
    return readUint32();
  }
}
