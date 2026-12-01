import 'package:flutter/widgets.dart';

/// Centralized motion tokens for LiberMatch's editorial feel.
///
/// Always pass durations through [resolve] when driving explicit or implicit
/// widget transitions so system accessibility preferences are respected.
abstract final class AppMotion {
  static const press = Duration(milliseconds: 95);
  static const fast = Duration(milliseconds: 190);
  static const medium = Duration(milliseconds: 280);
  static const cardTransition = Duration(milliseconds: 320);
  static const pageTransition = Duration(milliseconds: 360);

  static const Curve pressCurve = Curves.easeOutCubic;
  static const Curve standardCurve = Curves.easeOutCubic;
  static const Curve editorialCurve = Curves.easeOutQuart;

  static Duration resolve(BuildContext context, Duration duration) {
    return MediaQuery.disableAnimationsOf(context) ? Duration.zero : duration;
  }
}
