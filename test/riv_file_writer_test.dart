import 'package:co_rive/co_rive.dart';
import 'package:test/test.dart';

void main() {
  group('RivFileWriter', () {
    test('writes valid RIVE header', () {
      final writer = RivFileWriter();
      final bytes = writer.serialize([]);

      // First 4 bytes should be "RIVE"
      expect(bytes[0], 0x52); // R
      expect(bytes[1], 0x49); // I
      expect(bytes[2], 0x56); // V
      expect(bytes[3], 0x45); // E
    });

    test('writes major version 7', () {
      final writer = RivFileWriter();
      final bytes = writer.serialize([]);

      // After fingerprint (4 bytes), major version as varuint
      final reader = BinaryReader(bytes);
      reader.readBytes(4); // skip fingerprint
      expect(reader.readVarUint(), 7); // major version
    });

    test('serializes empty artboard', () {
      final artboard = RivObject(CoreType.artboard);
      artboard.addString(CoreProperty.name, 'Test');
      artboard.addFloat(CoreProperty.artboardWidth, 500);
      artboard.addFloat(CoreProperty.artboardHeight, 500);

      final writer = RivFileWriter();
      final bytes = writer.serialize([artboard]);

      // Should be parseable — starts with RIVE header
      expect(bytes.length, greaterThan(10));
      expect(bytes[0], 0x52);
      expect(bytes[1], 0x49);
      expect(bytes[2], 0x56);
      expect(bytes[3], 0x45);
    });

    test('ToC contains all used property types', () {
      final artboard = RivObject(CoreType.artboard);
      artboard.addString(CoreProperty.name, 'Test'); // string
      artboard.addFloat(CoreProperty.artboardWidth, 500); // float
      artboard.addUint(CoreProperty.parentId, 0); // uint

      final writer = RivFileWriter();
      final bytes = writer.serialize([artboard]);

      // Parse header
      final reader = BinaryReader(bytes);
      reader.readBytes(4); // fingerprint
      reader.readVarUint(); // major
      reader.readVarUint(); // minor
      reader.readVarUint(); // file ID

      // Read ToC property keys
      final keys = <int>[];
      while (true) {
        final key = reader.readVarUint();
        if (key == 0) break;
        keys.add(key);
      }

      // Should contain our 3 property keys
      expect(keys, containsAll([CoreProperty.name, CoreProperty.artboardWidth, CoreProperty.parentId]));
    });
  });

  group('RiveFileBuilder', () {
    test('builds minimal file with one artboard', () {
      final file = RiveFileBuilder();
      file.addArtboard(name: 'Test', width: 500, height: 500);

      final bytes = file.build();

      expect(bytes.length, greaterThan(10));
      // Verify RIVE header
      expect(bytes.sublist(0, 4), [0x52, 0x49, 0x56, 0x45]);
    });

    test('builds file with rectangle', () {
      final file = RiveFileBuilder();
      final artboard = file.addArtboard(
        name: 'Test',
        width: 500,
        height: 500,
      );

      artboard.addRectangle(
        x: 100,
        y: 100,
        shapeWidth: 200,
        shapeHeight: 200,
        fill: RiveColor.fromHex('#FF6B6B'),
      );

      final bytes = file.build();
      expect(bytes.length, greaterThan(50));
    });

    test('builds file with multiple shapes', () {
      final file = RiveFileBuilder();
      final artboard = file.addArtboard(
        name: 'Test',
        width: 500,
        height: 500,
      );

      artboard.addRectangle(
        x: 50,
        y: 50,
        shapeWidth: 100,
        shapeHeight: 100,
        fill: RiveColor.red,
      );

      artboard.addCircle(
        x: 300,
        y: 300,
        radius: 50,
        fill: RiveColor.blue,
        stroke: RiveColor.white,
        strokeWidth: 2,
      );

      artboard.addEllipse(
        x: 200,
        y: 200,
        radiusX: 80,
        radiusY: 40,
        fill: RiveColor.green,
      );

      final bytes = file.build();
      expect(bytes.length, greaterThan(100));
    });

    test('builds file with animation', () {
      final file = RiveFileBuilder();
      final artboard = file.addArtboard(
        name: 'Test',
        width: 500,
        height: 500,
      );

      final rectId = artboard.addRectangle(
        x: 100,
        y: 100,
        shapeWidth: 100,
        shapeHeight: 100,
        fill: RiveColor.red,
      );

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
            value: 100,
          ),
          AnimatedProperty(
            targetObjectId: rectId,
            propertyKey: CoreProperty.y,
            frame: 30,
            value: 50,
            interpolation: InterpolationType.cubic,
          ),
          AnimatedProperty(
            targetObjectId: rectId,
            propertyKey: CoreProperty.y,
            frame: 60,
            value: 100,
          ),
        ],
      );

      final bytes = file.build();
      expect(bytes.length, greaterThan(100));
    });

    test('builds file with state machine', () {
      final file = RiveFileBuilder();
      final artboard = file.addArtboard(
        name: 'Test',
        width: 500,
        height: 500,
      );

      artboard.addRectangle(
        x: 100,
        y: 100,
        shapeWidth: 100,
        shapeHeight: 100,
        fill: RiveColor.red,
      );

      final animId = artboard.addAnimation(
        'idle',
        durationFrames: 60,
        animatedProperties: [],
      );

      artboard.addStateMachine(
        'MainSM',
        inputs: [
          const BoolInput('isActive', value: false),
          const TriggerInput('tap'),
          const NumberInput('progress'),
        ],
        layers: [
          StateMachineLayerDef(
            name: 'MainLayer',
            states: [
              AnimationStateDef(name: 'Idle', animationId: animId),
              const AnimationStateDef(name: 'Active'),
            ],
            transitions: [
              const TransitionDef(
                durationMs: 300,
                conditions: [BoolCondition('isActive', value: true)],
              ),
            ],
          ),
        ],
      );

      final bytes = file.build();
      expect(bytes.length, greaterThan(150));
    });
  });

  group('RiveColor', () {
    test('fromHex with hash', () {
      final color = RiveColor.fromHex('#FF6B6B');
      expect(color.argb, 0xFFFF6B6B);
    });

    test('fromHex without hash', () {
      final color = RiveColor.fromHex('FF6B6B');
      expect(color.argb, 0xFFFF6B6B);
    });

    test('fromRGBA', () {
      final color = RiveColor.fromRGBA(255, 107, 107);
      expect(color.argb, 0xFFFF6B6B);
    });

    test('fromRGBA with alpha', () {
      final color = RiveColor.fromRGBA(255, 0, 0, 128);
      expect(color.argb, 0x80FF0000);
    });

    test('predefined colors', () {
      expect(RiveColor.white.argb, 0xFFFFFFFF);
      expect(RiveColor.black.argb, 0xFF000000);
      expect(RiveColor.transparent.argb, 0x00000000);
    });
  });
}
