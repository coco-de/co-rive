import 'package:co_rive/co_rive.dart';
import 'package:test/test.dart';

void main() {
  group('BinaryWriter', () {
    late BinaryWriter writer;

    setUp(() {
      writer = BinaryWriter();
    });

    test('writes single byte', () {
      writer.writeByte(0x42);
      expect(writer.toBytes(), [0x42]);
    });

    test('writes varuint small values (single byte)', () {
      writer.writeVarUint(0);
      expect(writer.toBytes(), [0]);

      writer.reset();
      writer.writeVarUint(1);
      expect(writer.toBytes(), [1]);

      writer.reset();
      writer.writeVarUint(127);
      expect(writer.toBytes(), [127]);
    });

    test('writes varuint multi-byte values', () {
      writer.writeVarUint(128);
      // 128 = 0b10000000 → LEB128: [0x80, 0x01]
      expect(writer.toBytes(), [0x80, 0x01]);

      writer.reset();
      writer.writeVarUint(300);
      // 300 = 0b100101100 → LEB128: [0xAC, 0x02]
      expect(writer.toBytes(), [0xAC, 0x02]);
    });

    test('writes varuint large values', () {
      writer.writeVarUint(16384);
      // 16384 = 0x4000 → LEB128: [0x80, 0x80, 0x01]
      expect(writer.toBytes(), [0x80, 0x80, 0x01]);
    });

    test('writes float32 in little-endian', () {
      writer.writeFloat32(1.0);
      // IEEE 754: 1.0 = 0x3F800000, little-endian: [0x00, 0x00, 0x80, 0x3F]
      expect(writer.toBytes(), [0x00, 0x00, 0x80, 0x3F]);
    });

    test('writes uint32 in little-endian', () {
      writer.writeUint32(1);
      expect(writer.toBytes(), [0x01, 0x00, 0x00, 0x00]);
    });

    test('writes string with length prefix', () {
      writer.writeString('AB');
      // length=2 as varuint, then UTF-8 bytes
      expect(writer.toBytes(), [2, 0x41, 0x42]);
    });

    test('writes empty string', () {
      writer.writeString('');
      expect(writer.toBytes(), [0]); // length=0
    });

    test('writes color as uint32 ARGB', () {
      writer.writeColor(0xFFFF6B6B);
      // Little-endian: [0x6B, 0x6B, 0xFF, 0xFF]
      expect(writer.toBytes(), [0x6B, 0x6B, 0xFF, 0xFF]);
    });
  });

  group('BinaryReader', () {
    test('reads varuint values', () {
      final writer = BinaryWriter();
      writer.writeVarUint(0);
      writer.writeVarUint(127);
      writer.writeVarUint(128);
      writer.writeVarUint(300);
      writer.writeVarUint(16384);

      final reader = BinaryReader(writer.toBytes());
      expect(reader.readVarUint(), 0);
      expect(reader.readVarUint(), 127);
      expect(reader.readVarUint(), 128);
      expect(reader.readVarUint(), 300);
      expect(reader.readVarUint(), 16384);
      expect(reader.isFinished, isTrue);
    });

    test('reads float32 round-trip', () {
      final writer = BinaryWriter();
      writer.writeFloat32(3.14);

      final reader = BinaryReader(writer.toBytes());
      expect(reader.readFloat32(), closeTo(3.14, 0.001));
    });

    test('reads string round-trip', () {
      final writer = BinaryWriter();
      writer.writeString('Hello, Rive!');

      final reader = BinaryReader(writer.toBytes());
      expect(reader.readString(), 'Hello, Rive!');
    });

    test('reads color round-trip', () {
      final writer = BinaryWriter();
      writer.writeColor(0xFFFF6B6B);

      final reader = BinaryReader(writer.toBytes());
      expect(reader.readColor(), 0xFFFF6B6B);
    });
  });
}
