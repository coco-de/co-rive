import 'dart:convert';

import '../builder/artboard_builder.dart';
import '../builder/rive_file_builder.dart';
import '../core/core_properties.dart';
import '../model/enums.dart';

/// Parses a JSON scene definition into a [RiveFileBuilder].
///
/// ## JSON Schema
///
/// ```json
/// {
///   "artboards": [
///     {
///       "name": "MyArtboard",
///       "width": 500,
///       "height": 500,
///       "shapes": [...],
///       "animations": [...],
///       "stateMachines": [...]
///     }
///   ]
/// }
/// ```
class SceneParser {
  /// Parses a JSON string into a [RiveFileBuilder].
  RiveFileBuilder parse(String jsonString) {
    final json = jsonDecode(jsonString) as Map<String, dynamic>;
    return parseMap(json);
  }

  /// Parses a decoded JSON map into a [RiveFileBuilder].
  RiveFileBuilder parseMap(Map<String, dynamic> json) {
    final file = RiveFileBuilder();
    final artboards = json['artboards'] as List<dynamic>? ?? [];

    for (final ab in artboards) {
      final abMap = ab as Map<String, dynamic>;
      _parseArtboard(file, abMap);
    }

    return file;
  }

  void _parseArtboard(RiveFileBuilder file, Map<String, dynamic> json) {
    final artboard = file.addArtboard(
      name: json['name'] as String? ?? 'Artboard',
      width: (json['width'] as num?)?.toDouble() ?? 500,
      height: (json['height'] as num?)?.toDouble() ?? 500,
      originX: (json['originX'] as num?)?.toDouble() ?? 0,
      originY: (json['originY'] as num?)?.toDouble() ?? 0,
    );

    // Track shape IDs by name for animation/SM references
    final shapeIds = <String, int>{};

    // Parse shapes
    final shapes = json['shapes'] as List<dynamic>? ?? [];
    for (final s in shapes) {
      final shape = s as Map<String, dynamic>;
      final id = _parseShape(artboard, shape);
      final name = shape['name'] as String?;
      if (name != null) {
        shapeIds[name] = id;
      }
    }

    // Parse animations
    final animations = json['animations'] as List<dynamic>? ?? [];
    final animIds = <String, int>{};
    for (final a in animations) {
      final anim = a as Map<String, dynamic>;
      final id = _parseAnimation(artboard, anim, shapeIds);
      final name = anim['name'] as String? ?? 'animation';
      animIds[name] = id;
    }

    // Parse state machines
    final stateMachines = json['stateMachines'] as List<dynamic>? ?? [];
    for (final sm in stateMachines) {
      _parseStateMachine(artboard, sm as Map<String, dynamic>, animIds);
    }
  }

  int _parseShape(ArtboardBuilder artboard, Map<String, dynamic> json) {
    final type = json['type'] as String? ?? 'rectangle';
    final x = (json['x'] as num?)?.toDouble() ?? 0;
    final y = (json['y'] as num?)?.toDouble() ?? 0;
    final name = json['name'] as String?;
    final fill = _parseColor(json['fill']);
    final stroke = _parseColor(json['stroke']);
    final strokeWidth = (json['strokeWidth'] as num?)?.toDouble() ?? 1;

    switch (type) {
      case 'rectangle':
      case 'rect':
        return artboard.addRectangle(
          x: x,
          y: y,
          shapeWidth: (json['width'] as num?)?.toDouble() ?? 100,
          shapeHeight: (json['height'] as num?)?.toDouble() ?? 100,
          cornerRadius: (json['cornerRadius'] as num?)?.toDouble() ?? 0,
          fill: fill,
          stroke: stroke,
          strokeWidth: strokeWidth,
          shapeName: name,
        );

      case 'ellipse':
        return artboard.addEllipse(
          x: x,
          y: y,
          radiusX: (json['radiusX'] as num?)?.toDouble() ?? 50,
          radiusY: (json['radiusY'] as num?)?.toDouble() ?? 50,
          fill: fill,
          stroke: stroke,
          strokeWidth: strokeWidth,
          shapeName: name,
        );

      case 'circle':
        return artboard.addCircle(
          x: x,
          y: y,
          radius: (json['radius'] as num?)?.toDouble() ?? 50,
          fill: fill,
          stroke: stroke,
          strokeWidth: strokeWidth,
          shapeName: name,
        );

      case 'path':
        final vertices = <PathVertex>[];
        final verts = json['vertices'] as List<dynamic>? ?? [];
        for (final v in verts) {
          final vm = v as Map<String, dynamic>;
          if (vm.containsKey('inX')) {
            vertices.add(CubicPathVertex(
              x: (vm['x'] as num).toDouble(),
              y: (vm['y'] as num).toDouble(),
              inX: (vm['inX'] as num).toDouble(),
              inY: (vm['inY'] as num).toDouble(),
              outX: (vm['outX'] as num).toDouble(),
              outY: (vm['outY'] as num).toDouble(),
            ));
          } else {
            vertices.add(PathVertex(
              (vm['x'] as num).toDouble(),
              (vm['y'] as num).toDouble(),
            ));
          }
        }
        return artboard.addPath(
          x: x,
          y: y,
          vertices: vertices,
          isClosed: json['closed'] as bool? ?? true,
          fill: fill,
          stroke: stroke,
          strokeWidth: strokeWidth,
          shapeName: name,
        );

      default:
        throw FormatException('Unknown shape type: $type');
    }
  }

  int _parseAnimation(
    ArtboardBuilder artboard,
    Map<String, dynamic> json,
    Map<String, int> shapeIds,
  ) {
    final name = json['name'] as String? ?? 'animation';
    final fps = json['fps'] as int? ?? 60;
    final duration = json['duration'] as int? ?? 60;
    final speed = (json['speed'] as num?)?.toDouble() ?? 1.0;
    final loopStr = json['loop'] as String? ?? 'loop';
    final loop = _parseLoopType(loopStr);

    final keyframes = <AnimatedProperty>[];
    final kfList = json['keyframes'] as List<dynamic>? ?? [];

    for (final kf in kfList) {
      final kfMap = kf as Map<String, dynamic>;
      final targetName = kfMap['target'] as String;
      final targetId = shapeIds[targetName];
      if (targetId == null) {
        throw FormatException(
          'Animation target "$targetName" not found in shapes',
        );
      }

      final property = kfMap['property'] as String;
      final propKey = _resolvePropertyKey(property);
      final frame = kfMap['frame'] as int;
      final value = (kfMap['value'] as num).toDouble();
      final interpStr = kfMap['interpolation'] as String? ?? 'linear';

      keyframes.add(AnimatedProperty(
        targetObjectId: targetId,
        propertyKey: propKey,
        frame: frame,
        value: value,
        interpolation: _parseInterpolation(interpStr),
      ));
    }

    return artboard.addAnimation(
      name,
      fps: fps,
      durationFrames: duration,
      speed: speed,
      loop: loop,
      animatedProperties: keyframes,
    );
  }

  void _parseStateMachine(
    ArtboardBuilder artboard,
    Map<String, dynamic> json,
    Map<String, int> animIds,
  ) {
    final name = json['name'] as String? ?? 'StateMachine';

    // Parse inputs
    final inputs = <StateMachineInput>[];
    final inputList = json['inputs'] as List<dynamic>? ?? [];
    for (final inp in inputList) {
      final inpMap = inp as Map<String, dynamic>;
      final inpName = inpMap['name'] as String;
      final inpType = inpMap['type'] as String;
      switch (inpType) {
        case 'trigger':
          inputs.add(TriggerInput(inpName));
        case 'bool':
          inputs.add(BoolInput(
            inpName,
            value: inpMap['value'] as bool? ?? false,
          ));
        case 'number':
          inputs.add(NumberInput(
            inpName,
            value: (inpMap['value'] as num?)?.toDouble() ?? 0,
          ));
        default:
          throw FormatException('Unknown input type: $inpType');
      }
    }

    // Parse layers
    final layers = <StateMachineLayerDef>[];
    final layerList = json['layers'] as List<dynamic>? ?? [];
    for (final layer in layerList) {
      final layerMap = layer as Map<String, dynamic>;
      final layerName = layerMap['name'] as String? ?? 'Layer';

      // Parse states
      final states = <AnimationStateDef>[];
      final stateList = layerMap['states'] as List<dynamic>? ?? [];
      for (final state in stateList) {
        final stateMap = state as Map<String, dynamic>;
        final stateName = stateMap['name'] as String;
        final animName = stateMap['animation'] as String?;
        final animId = animName != null ? animIds[animName] : null;
        states.add(AnimationStateDef(name: stateName, animationId: animId));
      }

      // Parse transitions
      final transitions = <TransitionDef>[];
      final transList = layerMap['transitions'] as List<dynamic>? ?? [];
      for (final trans in transList) {
        final transMap = trans as Map<String, dynamic>;
        final durationMs = transMap['duration'] as int? ?? 300;

        final conditions = <TransitionCondition>[];
        final condList = transMap['conditions'] as List<dynamic>? ?? [];
        for (final cond in condList) {
          final condMap = cond as Map<String, dynamic>;
          final condInput = condMap['input'] as String;
          final condType = condMap['type'] as String? ?? 'trigger';

          switch (condType) {
            case 'trigger':
              conditions.add(TriggerCondition(condInput));
            case 'bool':
              conditions.add(BoolCondition(
                condInput,
                value: condMap['value'] as bool? ?? true,
              ));
            case 'number':
              conditions.add(NumberCondition(
                condInput,
                op: _parseConditionOp(condMap['op'] as String? ?? '=='),
                value: (condMap['value'] as num).toDouble(),
              ));
          }
        }

        transitions.add(TransitionDef(
          durationMs: durationMs,
          conditions: conditions,
        ));
      }

      layers.add(StateMachineLayerDef(
        name: layerName,
        states: states,
        transitions: transitions,
      ));
    }

    artboard.addStateMachine(name, inputs: inputs, layers: layers);
  }

  // --- Helpers ---

  RiveColor? _parseColor(Object? value) {
    if (value == null) return null;
    if (value is String) return RiveColor.fromHex(value);
    if (value is int) return RiveColor.fromArgb(value);
    return null;
  }

  LoopType _parseLoopType(String value) {
    return switch (value.toLowerCase()) {
      'oneshot' || 'one_shot' || 'once' => LoopType.oneShot,
      'loop' => LoopType.loop,
      'pingpong' || 'ping_pong' => LoopType.pingPong,
      _ => LoopType.loop,
    };
  }

  InterpolationType _parseInterpolation(String value) {
    return switch (value.toLowerCase()) {
      'hold' => InterpolationType.hold,
      'linear' => InterpolationType.linear,
      'cubic' => InterpolationType.cubic,
      _ => InterpolationType.linear,
    };
  }

  ConditionOp _parseConditionOp(String value) {
    return switch (value) {
      '==' || 'eq' => ConditionOp.equal,
      '!=' || 'neq' => ConditionOp.notEqual,
      '<' || 'lt' => ConditionOp.lessThan,
      '<=' || 'lte' => ConditionOp.lessThanOrEqual,
      '>' || 'gt' => ConditionOp.greaterThan,
      '>=' || 'gte' => ConditionOp.greaterThanOrEqual,
      _ => ConditionOp.equal,
    };
  }

  int _resolvePropertyKey(String property) {
    return switch (property.toLowerCase()) {
      'x' => CoreProperty.x,
      'y' => CoreProperty.y,
      'rotation' => CoreProperty.rotation,
      'scalex' || 'scale_x' => CoreProperty.scaleX,
      'scaley' || 'scale_y' => CoreProperty.scaleY,
      'opacity' => CoreProperty.opacity,
      'width' => CoreProperty.pathWidth,
      'height' => CoreProperty.pathHeight,
      _ => throw FormatException('Unknown animatable property: $property'),
    };
  }
}
