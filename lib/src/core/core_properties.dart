// ignore_for_file: constant_identifier_names

import 'property_types.dart';

/// Core property keys from Rive's `dev/defs/` definitions.
///
/// Property keys are unique across ALL object types in Rive.
/// Key 0 is reserved as the null terminator.
///
/// Source: https://github.com/rive-app/rive-runtime/tree/main/dev/defs
abstract final class CoreProperty {
  // --- Component (base for most objects) ---
  static const int name = 4; // string

  // --- Artboard ---
  static const int artboardWidth = 7; // double (float)
  static const int artboardHeight = 8; // double (float)
  static const int artboardX = 9; // double (float)
  static const int artboardY = 10; // double (float)
  static const int artboardOriginX = 11; // double (float)
  static const int artboardOriginY = 12; // double (float)

  // --- Node (transform) --- verified from node.json + transform_component.json
  static const int x = 13; // double (float) ✓ node.json
  static const int y = 14; // double (float) ✓ node.json
  static const int rotation = 15; // double (float) ✓ transform_component.json
  static const int scaleX = 16; // double (float) ✓ transform_component.json
  static const int scaleY = 17; // double (float) ✓ transform_component.json
  static const int opacity = 18; // double (float) — world_transform_component.json

  // --- Parent ID ---
  static const int parentId = 5; // uint

  // --- Rectangle --- verified from shapes/rectangle.json
  static const int rectangleCornerRadiusTL = 31; // double (float) ✓
  static const int rectangleCornerRadiusTR = 161; // double (float) ✓ rectangle.json
  static const int rectangleCornerRadiusBL = 162; // double (float) ✓ rectangle.json
  static const int rectangleCornerRadiusBR = 163; // double (float) ✓ rectangle.json
  static const int rectangleLinkCornerRadius = 164; // bool (uint) ✓ rectangle.json

  // --- Parametric Path (Rectangle, Ellipse, etc.) --- verified from parametric_path.json
  static const int pathWidth = 20; // double (float) ✓
  static const int pathHeight = 21; // double (float) ✓

  // --- Solid Color ---
  static const int solidColorValue = 37; // color (uint32 ARGB)

  // --- Gradient ---
  static const int gradientStartX = 42; // double (float)
  static const int gradientStartY = 43; // double (float)
  static const int gradientEndX = 44; // double (float)
  static const int gradientEndY = 45; // double (float)
  static const int gradientOpacity = 46; // double (float)

  // --- Gradient Stop ---
  static const int gradientStopColor = 38; // color (uint32 ARGB)
  static const int gradientStopPosition = 39; // double (float)

  // --- Stroke ---
  static const int strokeThickness = 47; // double (float)
  static const int strokeCap = 48; // uint (enum)
  static const int strokeJoin = 49; // uint (enum)

  // --- Fill --- verified from shapes/paint/fill.json
  static const int fillRule = 40; // uint (enum: 0=nonZero, 1=evenOdd) ✓

  // --- Trim Path ---
  static const int trimStart = 114; // double (float)
  static const int trimEnd = 115; // double (float)
  static const int trimOffset = 116; // double (float)
  static const int trimModeType = 117; // uint (enum)

  // --- Linear Animation ---
  static const int animationFPS = 56; // uint
  static const int animationDuration = 57; // uint (frames)
  static const int animationSpeed = 58; // double (float)
  static const int animationLoopType = 59; // uint (0=oneShot, 1=loop, 2=pingPong)
  static const int animationWorkStart = 60; // uint
  static const int animationWorkEnd = 61; // uint
  static const int animationEnableWorkArea = 62; // bool

  // --- Keyed Object ---
  static const int keyedObjectId = 51; // uint (reference to target object)

  // --- Keyed Property ---
  static const int keyedPropertyKey = 53; // uint (property key being animated)

  // --- KeyFrame ---
  static const int keyFrameFrame = 67; // uint (frame number)
  static const int keyFrameInterpolationType = 68; // uint (0=hold, 1=linear, 2=cubic)
  static const int keyFrameInterpolatorId = 69; // uint

  // --- KeyFrame Double ---
  static const int keyFrameDoubleValue = 70; // double (float)

  // --- KeyFrame Color ---
  static const int keyFrameColorValue = 71; // color

  // --- Cubic Interpolator ---
  static const int cubicX1 = 63; // double (float)
  static const int cubicY1 = 64; // double (float)
  static const int cubicX2 = 65; // double (float)
  static const int cubicY2 = 66; // double (float)

  // --- State Machine ---
  static const int stateMachineName = 4; // string (shared with component name)

  // --- State Machine Input ---
  static const int stateMachineInputName = 138; // string

  // --- StateMachineBool ---
  static const int stateMachineBoolValue = 141; // bool (uint)

  // --- StateMachineNumber ---
  static const int stateMachineNumberValue = 142; // double (float)

  // --- Animation State ---
  static const int animationStateAnimationId = 149; // uint

  // --- Transition ---
  static const int transitionDuration = 158; // uint (ms)
  static const int transitionExitTime = 160; // uint
  static const int transitionConditionInputId = 155; // uint

  // --- Transition Condition ---
  static const int transitionConditionOp = 156; // uint (enum)

  // --- Transition Number Condition ---
  static const int transitionNumberConditionValue = 157; // double (float)

  // --- Vertex ---
  static const int vertexX = 24; // double (float)
  static const int vertexY = 25; // double (float)

  // --- Cubic Vertex ---
  static const int cubicVertexInX = 26; // double (float)
  static const int cubicVertexInY = 27; // double (float)
  static const int cubicVertexOutX = 28; // double (float)
  static const int cubicVertexOutY = 29; // double (float)

  // --- Path ---
  static const int pathIsClosed = 32; // bool (uint)

  // --- Polygon / Star ---
  static const int polygonPoints = 125; // uint
  static const int polygonCornerRadius = 126; // double (float)
  static const int starInnerRadius = 127; // double (float)

  // --- Text ---
  static const int textAlignValue = 281; // uint
  static const int textOverflow = 287; // uint
  static const int textSizing = 284; // uint

  // --- Text Run ---
  static const int textRunText = 285; // string

  // --- Text Style ---
  static const int textStyleFontSize = 142; // double (float) — same key as smNumberValue
  static const int textStyleFontAssetId = 279; // uint
}

/// Metadata about a property for ToC generation.
class PropertyMeta {
  const PropertyMeta(this.key, this.type);

  final int key;
  final PropertyType type;
}

/// Registry mapping property keys to their backing types.
///
/// Used to generate the Table of Contents.
final Map<int, PropertyType> propertyTypeRegistry = {
  CoreProperty.name: PropertyType.string,
  CoreProperty.artboardWidth: PropertyType.float,
  CoreProperty.artboardHeight: PropertyType.float,
  CoreProperty.artboardX: PropertyType.float,
  CoreProperty.artboardY: PropertyType.float,
  CoreProperty.artboardOriginX: PropertyType.float,
  CoreProperty.artboardOriginY: PropertyType.float,
  CoreProperty.x: PropertyType.float,
  CoreProperty.y: PropertyType.float,
  CoreProperty.rotation: PropertyType.float,
  CoreProperty.scaleX: PropertyType.float,
  CoreProperty.scaleY: PropertyType.float,
  CoreProperty.opacity: PropertyType.float,
  CoreProperty.parentId: PropertyType.uint,
  CoreProperty.solidColorValue: PropertyType.color,
  CoreProperty.strokeThickness: PropertyType.float,
  CoreProperty.strokeCap: PropertyType.uint,
  CoreProperty.strokeJoin: PropertyType.uint,
  CoreProperty.fillRule: PropertyType.uint,
  CoreProperty.rectangleCornerRadiusTL: PropertyType.float,
  CoreProperty.rectangleCornerRadiusTR: PropertyType.float,
  CoreProperty.rectangleCornerRadiusBL: PropertyType.float,
  CoreProperty.rectangleCornerRadiusBR: PropertyType.float,
  CoreProperty.gradientStartX: PropertyType.float,
  CoreProperty.gradientStartY: PropertyType.float,
  CoreProperty.gradientEndX: PropertyType.float,
  CoreProperty.gradientEndY: PropertyType.float,
  CoreProperty.gradientStopColor: PropertyType.color,
  CoreProperty.gradientStopPosition: PropertyType.float,
  CoreProperty.animationFPS: PropertyType.uint,
  CoreProperty.animationDuration: PropertyType.uint,
  CoreProperty.animationSpeed: PropertyType.float,
  CoreProperty.animationLoopType: PropertyType.uint,
  CoreProperty.keyedObjectId: PropertyType.uint,
  CoreProperty.keyedPropertyKey: PropertyType.uint,
  CoreProperty.keyFrameFrame: PropertyType.uint,
  CoreProperty.keyFrameInterpolationType: PropertyType.uint,
  CoreProperty.keyFrameDoubleValue: PropertyType.float,
  CoreProperty.keyFrameColorValue: PropertyType.color,
  CoreProperty.cubicX1: PropertyType.float,
  CoreProperty.cubicY1: PropertyType.float,
  CoreProperty.cubicX2: PropertyType.float,
  CoreProperty.cubicY2: PropertyType.float,
  CoreProperty.vertexX: PropertyType.float,
  CoreProperty.vertexY: PropertyType.float,
  CoreProperty.cubicVertexInX: PropertyType.float,
  CoreProperty.cubicVertexInY: PropertyType.float,
  CoreProperty.cubicVertexOutX: PropertyType.float,
  CoreProperty.cubicVertexOutY: PropertyType.float,
  CoreProperty.pathIsClosed: PropertyType.uint,
  CoreProperty.stateMachineInputName: PropertyType.string,
  CoreProperty.stateMachineBoolValue: PropertyType.uint,
  CoreProperty.stateMachineNumberValue: PropertyType.float,
  CoreProperty.animationStateAnimationId: PropertyType.uint,
  CoreProperty.transitionDuration: PropertyType.uint,
  CoreProperty.transitionConditionInputId: PropertyType.uint,
  CoreProperty.transitionConditionOp: PropertyType.uint,
  CoreProperty.transitionNumberConditionValue: PropertyType.float,
  CoreProperty.trimStart: PropertyType.float,
  CoreProperty.trimEnd: PropertyType.float,
  CoreProperty.trimOffset: PropertyType.float,
  CoreProperty.trimModeType: PropertyType.uint,
};
