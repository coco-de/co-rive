import 'package:co_rive/co_rive.dart';

/// Creates a simple interactive animation with shapes,
/// a bounce animation, and a state machine.
void main() async {
  final file = RiveFileBuilder();

  // Create artboard
  final artboard = file.addArtboard(
    name: 'Interactive Demo',
    width: 500,
    height: 500,
  );

  // --- Shapes ---

  // Background rectangle
  artboard.addRectangle(
    x: 250,
    y: 250,
    shapeWidth: 500,
    shapeHeight: 500,
    fill: RiveColor.fromHex('#1A1A2E'),
    shapeName: 'Background',
  );

  // Main circle
  final circleId = artboard.addCircle(
    x: 250,
    y: 250,
    radius: 60,
    fill: RiveColor.fromHex('#E94560'),
    shapeName: 'MainCircle',
  );

  // Accent rectangle
  artboard.addRectangle(
    x: 250,
    y: 400,
    shapeWidth: 300,
    shapeHeight: 4,
    fill: RiveColor.fromHex('#0F3460'),
    cornerRadius: 2,
    shapeName: 'Divider',
  );

  // Small decorative circles
  artboard.addCircle(
    x: 100,
    y: 100,
    radius: 15,
    fill: RiveColor.fromHex('#16213E'),
    stroke: RiveColor.fromHex('#E94560'),
    strokeWidth: 2,
    shapeName: 'Dot1',
  );

  artboard.addCircle(
    x: 400,
    y: 100,
    radius: 15,
    fill: RiveColor.fromHex('#16213E'),
    stroke: RiveColor.fromHex('#0F3460'),
    strokeWidth: 2,
    shapeName: 'Dot2',
  );

  // --- Animations ---

  // Bounce animation for the main circle
  final bounceAnimId = artboard.addAnimation(
    'bounce',
    fps: 60,
    durationFrames: 120, // 2 seconds
    loop: LoopType.loop,
    animatedProperties: [
      // Y position: bounce up and down
      AnimatedProperty(
        targetObjectId: circleId,
        propertyKey: CoreProperty.y,
        frame: 0,
        value: 250,
      ),
      AnimatedProperty(
        targetObjectId: circleId,
        propertyKey: CoreProperty.y,
        frame: 30,
        value: 180,
        interpolation: InterpolationType.cubic,
      ),
      AnimatedProperty(
        targetObjectId: circleId,
        propertyKey: CoreProperty.y,
        frame: 60,
        value: 250,
        interpolation: InterpolationType.cubic,
      ),
      AnimatedProperty(
        targetObjectId: circleId,
        propertyKey: CoreProperty.y,
        frame: 90,
        value: 180,
        interpolation: InterpolationType.cubic,
      ),
      AnimatedProperty(
        targetObjectId: circleId,
        propertyKey: CoreProperty.y,
        frame: 120,
        value: 250,
        interpolation: InterpolationType.cubic,
      ),
      // Scale X: pulse effect
      AnimatedProperty(
        targetObjectId: circleId,
        propertyKey: CoreProperty.scaleX,
        frame: 0,
        value: 1.0,
      ),
      AnimatedProperty(
        targetObjectId: circleId,
        propertyKey: CoreProperty.scaleX,
        frame: 30,
        value: 1.2,
        interpolation: InterpolationType.cubic,
      ),
      AnimatedProperty(
        targetObjectId: circleId,
        propertyKey: CoreProperty.scaleX,
        frame: 60,
        value: 1.0,
        interpolation: InterpolationType.cubic,
      ),
    ],
  );

  // Idle animation (no keyframes, just a placeholder)
  final idleAnimId = artboard.addAnimation(
    'idle',
    fps: 60,
    durationFrames: 60,
    loop: LoopType.loop,
    animatedProperties: [],
  );

  // --- State Machine ---

  artboard.addStateMachine(
    'InteractiveSM',
    inputs: [
      const BoolInput('isActive', value: false),
      const TriggerInput('tap'),
      const NumberInput('progress'),
    ],
    layers: [
      StateMachineLayerDef(
        name: 'MainLayer',
        states: [
          AnimationStateDef(name: 'Idle', animationId: idleAnimId),
          AnimationStateDef(name: 'Bouncing', animationId: bounceAnimId),
        ],
        transitions: [
          // Idle → Bouncing when isActive becomes true
          const TransitionDef(
            durationMs: 300,
            conditions: [BoolCondition('isActive', value: true)],
          ),
          // Bouncing → Idle when isActive becomes false
          const TransitionDef(
            durationMs: 300,
            conditions: [BoolCondition('isActive', value: false)],
          ),
        ],
      ),
    ],
  );

  // Export
  await file.exportToFile('interactive_demo.riv');
  print('Exported interactive_demo.riv');
  print('File size: ${file.build().length} bytes');
}
