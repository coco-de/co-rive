import '../core/core_properties.dart';
import '../core/core_types.dart';
import '../model/enums.dart';
import '../model/riv_object.dart';

/// Tracks object IDs within an artboard for parent-child references.
///
/// In Rive's binary format, parentId references the sequential component ID
/// assigned by the runtime as it reads objects. The Backboard is always
/// component 0, so artboard content IDs start from an offset.
class _IdAllocator {
  _IdAllocator(this._nextId);

  int _nextId;

  /// Allocates a new unique ID within this artboard scope.
  int allocate() => _nextId++;
}

/// A color helper that converts hex strings and components to ARGB int.
class RiveColor {
  const RiveColor._(this.argb);

  final int argb;

  /// Creates from ARGB integer (e.g., 0xFFFF6B6B).
  factory RiveColor.fromArgb(int argb) => RiveColor._(argb);

  /// Creates from hex string (e.g., '#FF6B6B' or 'FF6B6B').
  factory RiveColor.fromHex(String hex) {
    var h = hex.replaceAll('#', '');
    if (h.length == 6) h = 'FF$h';
    return RiveColor._(int.parse(h, radix: 16));
  }

  /// Creates from RGBA components (0-255).
  factory RiveColor.fromRGBA(int r, int g, int b, [int a = 255]) {
    return RiveColor._((a << 24) | (r << 16) | (g << 8) | b);
  }

  static const white = RiveColor._(0xFFFFFFFF);
  static const black = RiveColor._(0xFF000000);
  static const transparent = RiveColor._(0x00000000);
  static const red = RiveColor._(0xFFFF0000);
  static const green = RiveColor._(0xFF00FF00);
  static const blue = RiveColor._(0xFF0000FF);
}

/// Builds shapes and animations within an artboard.
///
/// This is the main API for constructing Rive content.
class ArtboardBuilder {
  /// Creates an artboard builder.
  ///
  /// [componentIdStart] is the component ID offset in the global file.
  /// The Backboard occupies ID 0, so the first artboard starts at 1.
  ArtboardBuilder({
    required this.name,
    required this.width,
    required this.height,
    this.originX = 0.0,
    this.originY = 0.0,
    int componentIdStart = 1,
  }) : _ids = _IdAllocator(componentIdStart);

  final String name;
  final double width;
  final double height;
  final double originX;
  final double originY;

  final _IdAllocator _ids;
  final List<RivObject> _objects = [];
  final Map<int, int> _objectIndexById = {};

  late final int _artboardId = _ids.allocate();

  /// All objects in this artboard (including the artboard itself).
  List<RivObject> get objects => List.unmodifiable(_objects);

  // ------------------------------------------------------------------
  // Shapes
  // ------------------------------------------------------------------

  /// Adds a rectangle shape.
  ///
  /// Returns the shape's internal ID for animation targeting.
  int addRectangle({
    required double x,
    required double y,
    required double shapeWidth,
    required double shapeHeight,
    double cornerRadius = 0,
    RiveColor? fill,
    RiveColor? stroke,
    double strokeWidth = 1,
    String? shapeName,
  }) {
    // Shape container
    final shapeId = _ids.allocate();
    final shape = RivObject(CoreType.shape);
    shape.addString(CoreProperty.name, shapeName ?? 'Rectangle');
    shape.addUint(CoreProperty.parentId, _artboardId);
    shape.addFloat(CoreProperty.x, x);
    shape.addFloat(CoreProperty.y, y);
    _addObject(shapeId, shape);

    // Rectangle path
    final rectId = _ids.allocate();
    final rect = RivObject(CoreType.rectangle);
    rect.addUint(CoreProperty.parentId, shapeId);
    rect.addFloat(CoreProperty.pathWidth, shapeWidth);
    rect.addFloat(CoreProperty.pathHeight, shapeHeight);
    if (cornerRadius > 0) {
      rect.addFloat(CoreProperty.rectangleCornerRadiusTL, cornerRadius);
      rect.addUint(CoreProperty.rectangleLinkCornerRadius, 1);
    }
    _addObject(rectId, rect);

    // Fill
    if (fill != null) {
      _addFill(shapeId, fill);
    }

    // Stroke
    if (stroke != null) {
      _addStroke(shapeId, stroke, strokeWidth);
    }

    return shapeId;
  }

  /// Adds an ellipse (circle) shape.
  int addEllipse({
    required double x,
    required double y,
    required double radiusX,
    required double radiusY,
    RiveColor? fill,
    RiveColor? stroke,
    double strokeWidth = 1,
    String? shapeName,
  }) {
    final shapeId = _ids.allocate();
    final shape = RivObject(CoreType.shape);
    shape.addString(CoreProperty.name, shapeName ?? 'Ellipse');
    shape.addUint(CoreProperty.parentId, _artboardId);
    shape.addFloat(CoreProperty.x, x);
    shape.addFloat(CoreProperty.y, y);
    _addObject(shapeId, shape);

    final ellipseId = _ids.allocate();
    final ellipse = RivObject(CoreType.ellipse);
    ellipse.addUint(CoreProperty.parentId, shapeId);
    ellipse.addFloat(CoreProperty.pathWidth, radiusX * 2);
    ellipse.addFloat(CoreProperty.pathHeight, radiusY * 2);
    _addObject(ellipseId, ellipse);

    if (fill != null) _addFill(shapeId, fill);
    if (stroke != null) _addStroke(shapeId, stroke, strokeWidth);

    return shapeId;
  }

  /// Adds a circle (convenience for equal-radius ellipse).
  int addCircle({
    required double x,
    required double y,
    required double radius,
    RiveColor? fill,
    RiveColor? stroke,
    double strokeWidth = 1,
    String? shapeName,
  }) {
    return addEllipse(
      x: x,
      y: y,
      radiusX: radius,
      radiusY: radius,
      fill: fill,
      stroke: stroke,
      strokeWidth: strokeWidth,
      shapeName: shapeName ?? 'Circle',
    );
  }

  /// Adds a custom path shape defined by vertices.
  int addPath({
    required double x,
    required double y,
    required List<PathVertex> vertices,
    bool isClosed = true,
    RiveColor? fill,
    RiveColor? stroke,
    double strokeWidth = 1,
    String? shapeName,
  }) {
    final shapeId = _ids.allocate();
    final shape = RivObject(CoreType.shape);
    shape.addString(CoreProperty.name, shapeName ?? 'Path');
    shape.addUint(CoreProperty.parentId, _artboardId);
    shape.addFloat(CoreProperty.x, x);
    shape.addFloat(CoreProperty.y, y);
    _addObject(shapeId, shape);

    final pathId = _ids.allocate();
    final path = RivObject(CoreType.pointsPath);
    path.addUint(CoreProperty.parentId, shapeId);
    path.addUint(CoreProperty.pathIsClosed, isClosed ? 1 : 0);
    _addObject(pathId, path);

    for (final vertex in vertices) {
      final vId = _ids.allocate();
      if (vertex is CubicPathVertex) {
        final v = RivObject(CoreType.cubicVertex);
        v.addUint(CoreProperty.parentId, pathId);
        v.addFloat(CoreProperty.vertexX, vertex.x);
        v.addFloat(CoreProperty.vertexY, vertex.y);
        v.addFloat(CoreProperty.cubicVertexInX, vertex.inX);
        v.addFloat(CoreProperty.cubicVertexInY, vertex.inY);
        v.addFloat(CoreProperty.cubicVertexOutX, vertex.outX);
        v.addFloat(CoreProperty.cubicVertexOutY, vertex.outY);
        _addObject(vId, v);
      } else {
        final v = RivObject(CoreType.straightVertex);
        v.addUint(CoreProperty.parentId, pathId);
        v.addFloat(CoreProperty.vertexX, vertex.x);
        v.addFloat(CoreProperty.vertexY, vertex.y);
        _addObject(vId, v);
      }
    }

    if (fill != null) _addFill(shapeId, fill);
    if (stroke != null) _addStroke(shapeId, stroke, strokeWidth);

    return shapeId;
  }

  // ------------------------------------------------------------------
  // Animation (Phase 2)
  // ------------------------------------------------------------------

  /// Adds a linear animation to this artboard.
  ///
  /// Returns the animation's ID for state machine references.
  int addAnimation(
    String animationName, {
    int fps = 60,
    int durationFrames = 60,
    double speed = 1.0,
    LoopType loop = LoopType.loop,
    required List<AnimatedProperty> animatedProperties,
  }) {
    final animId = _ids.allocate();
    final anim = RivObject(CoreType.linearAnimation);
    anim.addString(CoreProperty.name, animationName);
    anim.addUint(CoreProperty.animationFPS, fps);
    anim.addUint(CoreProperty.animationDuration, durationFrames);
    anim.addFloat(CoreProperty.animationSpeed, speed);
    anim.addUint(CoreProperty.animationLoopType, loop.value);
    _addObject(animId, anim);

    // Group keyframes by target object
    final byTarget = <int, List<AnimatedProperty>>{};
    for (final prop in animatedProperties) {
      byTarget.putIfAbsent(prop.targetObjectId, () => []).add(prop);
    }

    for (final entry in byTarget.entries) {
      final keyedObjId = _ids.allocate();
      final keyedObj = RivObject(CoreType.keyedObject);
      keyedObj.addUint(CoreProperty.keyedObjectId, entry.key);
      _addObject(keyedObjId, keyedObj);

      // Group by property key
      final byProp = <int, List<AnimatedProperty>>{};
      for (final prop in entry.value) {
        byProp.putIfAbsent(prop.propertyKey, () => []).add(prop);
      }

      for (final propEntry in byProp.entries) {
        final keyedPropId = _ids.allocate();
        final keyedProp = RivObject(CoreType.keyedProperty);
        keyedProp.addUint(CoreProperty.keyedPropertyKey, propEntry.key);
        _addObject(keyedPropId, keyedProp);

        // Write keyframes sorted by frame
        final sortedProps = propEntry.value
          ..sort((a, b) => a.frame.compareTo(b.frame));
        for (final kf in sortedProps) {
          final kfId = _ids.allocate();
          final keyframe = RivObject(CoreType.keyFrameDouble);
          keyframe.addUint(CoreProperty.keyFrameFrame, kf.frame);
          keyframe.addFloat(CoreProperty.keyFrameDoubleValue, kf.value);
          keyframe.addUint(
            CoreProperty.keyFrameInterpolationType,
            kf.interpolation.value,
          );
          _addObject(kfId, keyframe);
        }
      }
    }

    return animId;
  }

  // ------------------------------------------------------------------
  // State Machine (Phase 2)
  // ------------------------------------------------------------------

  /// Adds a state machine to this artboard.
  int addStateMachine(
    String smName, {
    required List<StateMachineInput> inputs,
    required List<StateMachineLayerDef> layers,
  }) {
    final smId = _ids.allocate();
    final sm = RivObject(CoreType.stateMachine);
    sm.addString(CoreProperty.name, smName);
    _addObject(smId, sm);

    // Inputs
    final inputIds = <String, int>{};
    for (final input in inputs) {
      final inputId = _ids.allocate();
      inputIds[input.name] = inputId;

      final int typeKey;
      switch (input) {
        case TriggerInput():
          typeKey = CoreType.stateMachineTrigger;
        case BoolInput():
          typeKey = CoreType.stateMachineBool;
        case NumberInput():
          typeKey = CoreType.stateMachineNumber;
      }

      final obj = RivObject(typeKey);
      obj.addString(CoreProperty.stateMachineInputName, input.name);
      if (input is BoolInput) {
        obj.addUint(CoreProperty.stateMachineBoolValue, input.value ? 1 : 0);
      }
      if (input is NumberInput) {
        obj.addFloat(CoreProperty.stateMachineNumberValue, input.value);
      }
      _addObject(inputId, obj);
    }

    // Layers
    for (final layer in layers) {
      final layerId = _ids.allocate();
      final layerObj = RivObject(CoreType.stateMachineLayer);
      layerObj.addString(CoreProperty.name, layer.name);
      _addObject(layerId, layerObj);

      // Entry state (always first)
      final entryId = _ids.allocate();
      _addObject(entryId, RivObject(CoreType.entryState));

      // Any state
      final anyId = _ids.allocate();
      _addObject(anyId, RivObject(CoreType.anyState));

      // Exit state
      final exitId = _ids.allocate();
      _addObject(exitId, RivObject(CoreType.exitState));

      // Animation states
      final stateIds = <String, int>{};
      for (final state in layer.states) {
        final stateId = _ids.allocate();
        stateIds[state.name] = stateId;
        final stateObj = RivObject(CoreType.animationState);
        stateObj.addString(CoreProperty.name, state.name);
        if (state.animationId != null) {
          stateObj.addUint(
            CoreProperty.animationStateAnimationId,
            state.animationId!,
          );
        }
        _addObject(stateId, stateObj);
      }

      // Transitions
      for (final transition in layer.transitions) {
        final transId = _ids.allocate();
        final transObj = RivObject(CoreType.stateTransition);
        transObj.addUint(
          CoreProperty.transitionDuration,
          transition.durationMs,
        );
        _addObject(transId, transObj);

        // Conditions
        for (final cond in transition.conditions) {
          final condId = _ids.allocate();
          final int condType;
          switch (cond) {
            case TriggerCondition():
              condType = CoreType.transitionTriggerCondition;
            case BoolCondition():
              condType = CoreType.transitionBoolCondition;
            case NumberCondition():
              condType = CoreType.transitionNumberCondition;
          }

          final condObj = RivObject(condType);
          final inputRefId = inputIds[cond.inputName];
          if (inputRefId != null) {
            condObj.addUint(CoreProperty.transitionConditionInputId, inputRefId);
          }
          if (cond is NumberCondition) {
            condObj.addUint(CoreProperty.transitionConditionOp, cond.op.value);
            condObj.addFloat(
              CoreProperty.transitionNumberConditionValue,
              cond.value,
            );
          }
          _addObject(condId, condObj);
        }
      }
    }

    return smId;
  }

  // ------------------------------------------------------------------
  // Internal helpers
  // ------------------------------------------------------------------

  void _addFill(int parentId, RiveColor color) {
    final fillId = _ids.allocate();
    final fill = RivObject(CoreType.fill);
    fill.addUint(CoreProperty.parentId, parentId);
    _addObject(fillId, fill);

    final colorId = _ids.allocate();
    final solidColor = RivObject(CoreType.solidColor);
    solidColor.addUint(CoreProperty.parentId, fillId);
    solidColor.addColor(CoreProperty.solidColorValue, color.argb);
    _addObject(colorId, solidColor);
  }

  void _addStroke(int parentId, RiveColor color, double width) {
    final strokeId = _ids.allocate();
    final strokeObj = RivObject(CoreType.stroke);
    strokeObj.addUint(CoreProperty.parentId, parentId);
    strokeObj.addFloat(CoreProperty.strokeThickness, width);
    _addObject(strokeId, strokeObj);

    final colorId = _ids.allocate();
    final solidColor = RivObject(CoreType.solidColor);
    solidColor.addUint(CoreProperty.parentId, strokeId);
    solidColor.addColor(CoreProperty.solidColorValue, color.argb);
    _addObject(colorId, solidColor);
  }

  void _addObject(int id, RivObject object) {
    _objectIndexById[id] = _objects.length;
    _objects.add(object);
  }

  /// Builds the artboard [RivObject] and prepends it to the object list.
  List<RivObject> build() {
    final artboard = RivObject(CoreType.artboard);
    artboard.addString(CoreProperty.name, name);
    artboard.addFloat(CoreProperty.artboardWidth, width);
    artboard.addFloat(CoreProperty.artboardHeight, height);
    artboard.addFloat(CoreProperty.artboardOriginX, originX);
    artboard.addFloat(CoreProperty.artboardOriginY, originY);
    return [artboard, ..._objects];
  }
}

// ------------------------------------------------------------------
// Supporting data classes
// ------------------------------------------------------------------

/// A straight line vertex.
class PathVertex {
  const PathVertex(this.x, this.y);
  final double x;
  final double y;
}

/// A cubic bezier vertex with control points.
class CubicPathVertex extends PathVertex {
  const CubicPathVertex({
    required double x,
    required double y,
    required this.inX,
    required this.inY,
    required this.outX,
    required this.outY,
  }) : super(x, y);

  final double inX;
  final double inY;
  final double outX;
  final double outY;
}

/// Defines a keyframe targeting a specific object property.
class AnimatedProperty {
  const AnimatedProperty({
    required this.targetObjectId,
    required this.propertyKey,
    required this.frame,
    required this.value,
    this.interpolation = InterpolationType.linear,
  });

  final int targetObjectId;
  final int propertyKey;
  final int frame;
  final double value;
  final InterpolationType interpolation;
}

// ------------------------------------------------------------------
// State Machine data classes
// ------------------------------------------------------------------

sealed class StateMachineInput {
  const StateMachineInput(this.name);
  final String name;
}

class TriggerInput extends StateMachineInput {
  const TriggerInput(super.name);
}

class BoolInput extends StateMachineInput {
  const BoolInput(super.name, {this.value = false});
  final bool value;
}

class NumberInput extends StateMachineInput {
  const NumberInput(super.name, {this.value = 0});
  final double value;
}

class StateMachineLayerDef {
  const StateMachineLayerDef({
    required this.name,
    required this.states,
    required this.transitions,
  });

  final String name;
  final List<AnimationStateDef> states;
  final List<TransitionDef> transitions;
}

class AnimationStateDef {
  const AnimationStateDef({
    required this.name,
    this.animationId,
  });

  final String name;
  final int? animationId;
}

class TransitionDef {
  const TransitionDef({
    this.durationMs = 300,
    required this.conditions,
  });

  final int durationMs;
  final List<TransitionCondition> conditions;
}

sealed class TransitionCondition {
  const TransitionCondition(this.inputName);
  final String inputName;
}

class TriggerCondition extends TransitionCondition {
  const TriggerCondition(super.inputName);
}

class BoolCondition extends TransitionCondition {
  const BoolCondition(super.inputName, {required this.value});
  final bool value;
}

class NumberCondition extends TransitionCondition {
  const NumberCondition(
    super.inputName, {
    required this.op,
    required this.value,
  });

  final ConditionOp op;
  final double value;
}
