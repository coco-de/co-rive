// ignore_for_file: constant_identifier_names

/// Core object type keys from Rive's `dev/defs/` definitions.
///
/// Each type key uniquely identifies an object class in the .riv binary.
/// Source: https://github.com/rive-app/rive-runtime/tree/main/dev/defs
abstract final class CoreType {
  // --- Artboard & Components ---
  static const int artboard = 1;
  static const int node = 2;
  static const int shape = 3;
  static const int group = 21;

  // --- Shapes ---
  static const int rectangle = 7;
  static const int ellipse = 4;
  static const int triangle = 137;
  static const int polygon = 148;
  static const int star = 149;
  static const int straightVertex = 5;
  static const int cubicVertex = 36;
  static const int pointsPath = 16;
  static const int clippingShape = 42;

  // --- Paint ---
  static const int fill = 40;
  static const int stroke = 41;
  static const int solidColor = 18;
  static const int linearGradient = 22;
  static const int radialGradient = 23;
  static const int gradientStop = 19;
  static const int trimPath = 47;

  // --- Transform ---
  static const int transformComponent = 38;

  // --- Animation ---
  static const int linearAnimation = 31;
  static const int keyedObject = 25;
  static const int keyedProperty = 26;
  static const int keyFrameDouble = 30;
  static const int keyFrameId = 50;
  static const int keyFrameColor = 37;
  static const int keyFrameBool = 174;
  static const int cubicInterpolator = 28;
  static const int cubicEaseInterpolator = 151;

  // --- State Machine ---
  static const int stateMachine = 53;
  static const int stateMachineLayer = 56;
  static const int stateMachineLayerComponent = 63;
  static const int entryState = 63;
  static const int exitState = 64;
  static const int anyState = 62;
  static const int animationState = 61;
  static const int blendState1D = 76;
  static const int blendStateDirect = 73;
  static const int transition = 65;
  static const int stateTransition = 68;
  static const int blendAnimationDirect = 74;
  static const int blendAnimation1D = 77;
  static const int transitionCondition = 67;
  static const int transitionTriggerCondition = 68;
  static const int transitionBoolCondition = 71;
  static const int transitionNumberCondition = 70;

  // --- State Machine Inputs ---
  static const int stateMachineTrigger = 58;
  static const int stateMachineBool = 59;
  static const int stateMachineNumber = 56;

  // --- Events ---
  static const int riveEvent = 128;
  static const int openUrlEvent = 173;

  // --- Text ---
  static const int text = 125;
  static const int textRun = 133;
  static const int textStyle = 144;
  static const int textValueRun = 135;

  // --- Bones ---
  static const int bone = 40;
  static const int rootBone = 41;
  static const int skin = 43;
  static const int tendon = 44;

  // --- Nested Artboard ---
  static const int nestedArtboard = 92;
}
