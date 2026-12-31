import '../models/move_action.dart';
import '../models/liquid_layer.dart';
import '../models/tube.dart';

class PourResult {
  const PourResult(this.tubes, this.action);

  final List<Tube> tubes;
  final MoveAction action;
}

class PourRules {
  const PourRules();

  int unitsToPour(Tube source, Tube destination) {
    if (source.isEmpty ||
        destination.isFull ||
        (!destination.isEmpty && destination.topColor != source.topColor)) {
      return 0;
    }
    return source.topRun < destination.remainingCapacity
        ? source.topRun
        : destination.remainingCapacity;
  }

  PourResult? pour(List<Tube> tubes, int sourceIndex, int destinationIndex) {
    if (sourceIndex < 0 ||
        destinationIndex < 0 ||
        sourceIndex >= tubes.length ||
        destinationIndex >= tubes.length ||
        sourceIndex == destinationIndex) {
      return null;
    }

    final source = tubes[sourceIndex];
    final destination = tubes[destinationIndex];
    final amount = unitsToPour(source, destination);
    if (amount == 0) return null;

    final colorId = source.topColor!;
    final updatedSourceLayers = source.layers.toList();
    final sourceTop = updatedSourceLayers.removeLast();
    if (sourceTop.units > amount) {
      updatedSourceLayers.add(
        (sourceTop.units - amount) == 0
            ? sourceTop
            : _layer(colorId, sourceTop.units - amount),
      );
    }

    final updatedDestinationLayers = destination.layers.toList();
    if (updatedDestinationLayers.isNotEmpty &&
        updatedDestinationLayers.last.colorId == colorId) {
      final top = updatedDestinationLayers.removeLast();
      updatedDestinationLayers.add(_layer(colorId, top.units + amount));
    } else {
      updatedDestinationLayers.add(_layer(colorId, amount));
    }

    final updated = tubes.toList();
    updated[sourceIndex] = source.withLayers(updatedSourceLayers);
    updated[destinationIndex] = destination.withLayers(updatedDestinationLayers);

    return PourResult(
      List.unmodifiable(updated),
      MoveAction(
        sourceIndex: sourceIndex,
        destinationIndex: destinationIndex,
        colorId: colorId,
        units: amount,
      ),
    );
  }

  bool isComplete(Tube tube) =>
      tube.isEmpty ||
      (tube.isFull && tube.layers.length == 1 && tube.layers.single.units == tube.capacity);

  bool hasWon(List<Tube> tubes) => tubes.every(isComplete);

  bool hasAnyMove(List<Tube> tubes) {
    for (var source = 0; source < tubes.length; source++) {
      for (var destination = 0; destination < tubes.length; destination++) {
        if (source == destination) continue;
        if (unitsToPour(tubes[source], tubes[destination]) > 0) return true;
      }
    }
    return false;
  }

  LiquidLayer _layer(int colorId, int units) =>
      LiquidLayer(colorId: colorId, units: units);
}
