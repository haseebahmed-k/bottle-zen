class LiquidLayer {
  const LiquidLayer({required this.colorId, required this.units})
      : assert(units > 0);

  final int colorId;
  final int units;

  @override
  bool operator ==(Object other) =>
      other is LiquidLayer &&
      other.colorId == colorId &&
      other.units == units;

  @override
  int get hashCode => Object.hash(colorId, units);
}
