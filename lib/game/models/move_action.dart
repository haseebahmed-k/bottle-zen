class MoveAction {
  const MoveAction({
    required this.sourceIndex,
    required this.destinationIndex,
    required this.colorId,
    required this.units,
  });

  final int sourceIndex;
  final int destinationIndex;
  final int colorId;
  final int units;
}
