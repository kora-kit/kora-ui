import 'package:flutter/foundation.dart';

@immutable
class BrickMaterials {
  const new({
    this.barBlur = 24,
    this.thinBlur = 12,
    this.thickBlur = 40,
    this.barSaturation = 1.8,
  });

  final double barBlur;
  final double thinBlur;
  final double thickBlur;
  final double barSaturation;
}
