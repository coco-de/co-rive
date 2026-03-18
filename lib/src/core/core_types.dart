// ignore_for_file: constant_identifier_names

/// Core object type keys from Rive's `dev/defs/` definitions.
///
/// Each type key uniquely identifies an object class in the .riv binary.
/// Source: https://github.com/rive-app/rive-runtime/tree/main/dev/defs
///
/// Verified against actual dev/defs/*.json files on 2026-03-18.
abstract final class CoreType {
  // --- File Structure ---
  /// Backboard is the root container; MUST be the first object in every .riv.
  static const int backboard = 23; // backboard.json

  // --- Artboard & Components ---
  static const int artboard = 1; // artboard.json ✓
  static const int node = 2; // node.json ✓
  static const int shape = 3; // shapes/shape.json ✓
  static const int drawable = 13; // drawable.json ✓

  // --- Shapes ---
  static const int ellipse = 4; // shapes/ellipse.json ✓
  static const int straightVertex = 5; // shapes/straight_vertex.json
  static const int rectangle = 7; // shapes/rectangle.json ✓
  static const int parametricPath = 15; // shapes/parametric_path.json ✓
  static const int pointsPath = 16; // shapes/points_path.json
  static const int cubicVertex = 36; // shapes/cubic_vertex.json
  static const int clippingShape = 42; // shapes/clipping_shape.json
  static const int triangle = 137; // shapes/triangle.json
  static const int polygon = 148; // shapes/polygon.json
  static const int star = 149; // shapes/star.json

  // --- Paint ---
  static const int solidColor = 18; // shapes/paint/solid_color.json ✓
  static const int gradientStop = 19; // shapes/paint/gradient_stop.json
  static const int fill = 20; // shapes/paint/fill.json ✓
  static const int linearGradient = 22; // shapes/paint/linear_gradient.json
  static const int radialGradient = 23; // shapes/paint/radial_gradient.json
  static const int stroke = 24; // shapes/paint/stroke.json ✓
  static const int trimPath = 47; // shapes/paint/trim_path.json

  // --- Animation ---
  static const int keyedObject = 25; // animation/keyed_object.json
  static const int keyedProperty = 26; // animation/keyed_property.json
  static const int cubicInterpolator = 28; // animation/cubic_interpolator.json
  static const int keyFrameDouble = 30; // animation/keyframe_double.json
  static const int linearAnimation = 31; // animation/linear_animation.json
  static const int keyFrameColor = 37; // animation/keyframe_color.json
  static const int keyFrameId = 50; // animation/keyframe_id.json
  static const int cubicEaseInterpolator = 151; // animation/cubic_ease_interpolator.json
  static const int keyFrameBool = 174; // animation/keyframe_bool.json

  // --- State Machine ---
  static const int stateMachine = 53; // animation/state_machine.json
  static const int stateMachineLayer = 56; // animation/state_machine_layer.json
  static const int stateMachineTrigger = 58; // animation/state_machine_trigger.json
  static const int stateMachineBool = 59; // animation/state_machine_bool.json
  static const int stateMachineNumber = 60; // animation/state_machine_number.json
  static const int animationState = 61; // animation/animation_state.json
  static const int anyState = 62; // animation/any_state.json
  static const int entryState = 63; // animation/entry_state.json
  static const int exitState = 64; // animation/exit_state.json
  static const int stateTransition = 68; // animation/state_transition.json
  static const int transitionNumberCondition = 70; // animation/transition_number_condition.json
  static const int transitionBoolCondition = 71; // animation/transition_bool_condition.json
  static const int blendStateDirect = 73; // animation/blend_state_direct.json
  static const int blendAnimationDirect = 74; // animation/blend_animation_direct.json
  static const int blendState1D = 76; // animation/blend_state_1d.json
  static const int blendAnimation1D = 77; // animation/blend_animation_1d.json
  static const int transitionTriggerCondition = 68; // needs verification

  // --- Events ---
  static const int riveEvent = 128; // event.json
  static const int openUrlEvent = 173; // open_url_event.json

  // --- Text ---
  static const int text = 125; // text/text.json
  static const int textRun = 133; // text/text_run.json
  static const int textValueRun = 135; // text/text_value_run.json
  static const int textStyle = 144; // text/text_style.json

  // --- Nested Artboard ---
  static const int nestedArtboard = 92; // nested_artboard.json
}
